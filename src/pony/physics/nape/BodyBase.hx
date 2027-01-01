package pony.physics.nape;

import haxe.io.Bytes;
import nape.callbacks.BodyCallback;
import nape.callbacks.BodyListener;
import nape.callbacks.CbEvent;
import nape.callbacks.CbType;
import nape.callbacks.InteractionCallback;
import nape.callbacks.InteractionListener;
import nape.callbacks.InteractionType;
import nape.callbacks.Listener;
import nape.dynamics.InteractionFilter;
import nape.geom.Vec2;
import nape.phys.Body;
import nape.phys.BodyType;
import nape.phys.Material;
import nape.space.Space;
import pony.events.Event0;
import pony.events.Event1;
import pony.events.Signal0;
import pony.events.Signal1;
import pony.events.Signal2;
import pony.geom.Point;
import pony.geom.Rect;
import pony.math.MathTools;
import pony.time.DeltaTime;

/**
 * BodyBase
 * @author AxGord <axgord@gmail.com>
 */
#if (haxe_ver >= 4.2) abstract #end
class BodyBase implements pony.magic.HasSignal implements pony.magic.HasLink implements pony.magic.HasAbstract {

	public static var BODYMAP: Map<Int, BodyBase> = [];

	public var body(default, null): Body;
	public var group(default, null): NapeGroup;

	public var angularVel(link, link): Float = body.angularVel;
	public var rotation(link, link): Float = body.rotation;
	public var pos(get, set): Point<Float>;

	@:auto public var onDestroy: Signal0;
	@:auto public var onPos: Signal2<Float, Float>;
	@:auto public var onRotation: Signal1<Float>;
	@:auto public var onOut: Signal0;
	public var anchor: Vec2;
	public var limits: Rect<Float>;

	private var addedListeners: Array<Listener> = [];
	private var events0: Array<Event0> = [];
	private var events1: Array<Event1<Int>> = [];
	private var cbt: CbType;
	private var material: Material;
	private var lookAtTarget: Float;
	private var lookAtVelocity: Float;
	private var lookAtDirrect: Int;
	private var _space: Space;

	private function new(
		?pos: Point<Float>, space: Space, limits: Rect<Float>, isStatic: Bool = false, isBullet: Bool = false, ?pbody: Body, ?anchor: Vec2,
		?group: NapeGroup
	) {
		this.limits = limits;
		this.group = group;
		if (anchor == null) anchor = new Vec2();
		this.anchor = anchor;
		if (pbody == null) {
			body = new Body(isStatic ? BodyType.STATIC : isBullet ? BodyType.KINEMATIC : BodyType.DYNAMIC);
		} else {
			body = pbody;
			if (isStatic)
				body.type = BodyType.STATIC;
			else if (isBullet)
				body.type = BodyType.KINEMATIC;
		}
		if (pos != null) body.position = new Vec2(pos.x - anchor.x, pos.y - anchor.y);
		BODYMAP[body.id] = this;
		body.isBullet = isBullet;
		init();
		body.space = space;
		cbt = new CbType();
		body.cbTypes.add(cbt);
		if (group != null) body.cbTypes.add(group.cbt);
		if (isStatic) return;
		addListener(new BodyListener(CbEvent.WAKE, cbt, wakeHandler));
		addListener(new BodyListener(CbEvent.SLEEP, cbt, sleepHandler));
		DeltaTime.update << updateHandler;
	}

	private function get_pos(): Point<Float> {
		return new Point<Float>(body.position.x - anchor.x, body.position.y - anchor.y);
	}

	private function set_pos(p: Point<Float>): Point<Float> {
		body.position.setxy(p.x + anchor.x, p.y + anchor.y);
		ePos.dispatch(p.x, p.y);
		return p;
	}

	public inline function scale(x: Float, y: Float): Void {
		body.scaleShapes(x, y);
	}

	public inline function lookAt(x: Float, y: Float): Void {
		rotation = Math.atan2(y - pos.y, x - pos.x);
	}

	public inline function lookAtPoint(p: Point<Float>): Void {
		lookAt(p.x, p.y);
	}

	public inline function setSpeed(v: Float): Void {
		body.velocity = new Vec2(v * Math.cos(rotation), v * Math.sin(rotation));
	}

	public inline function addSpeed(v: Float): Void {
		body.velocity = new Vec2(body.velocity.x + v * Math.cos(rotation), body.velocity.y + v * Math.sin(rotation));
	}

	public function getCacheId(): Bytes return null;

	public function lookAtVelLin(x: Float, y: Float, vel: Float): Void {
		lookAtVelocity = vel;
		lookAtTarget = Math.atan2(y - pos.y, x - pos.x);
		// normalize rotation before look at with velocity
		if (rotation >= Math.PI) rotation -= 2 * Math.PI;
		if (rotation <= -Math.PI) rotation += 2 * Math.PI;
		if (Math.abs(rotation) > Math.PI / 2 && Math.abs(lookAtTarget) > Math.PI / 2) {
			final nR: Bool = rotation < 0;
			final nL: Bool = lookAtTarget < 0;
			if (nR != nL) {
				if (nR)
					lookAtTarget -= 2 * Math.PI;
				else
					lookAtTarget += 2 * Math.PI;
			}
		}
		lookAtDirrect = lookAtTarget > rotation ? 1 : -1;
		if (lookAtTarget == rotation) lookAtDirrect = 0;
		angularVel = lookAtDirrect * vel;
		if (lookAtDirrect == 0) return;
		DeltaTime.update.add(checkLookAtHandler, 2);
		checkLookAtHandler();
	}

	public function wake(): Void {
		if (_space == null) return;
		body.space = _space;
		_space = null;
		if (body.type != BodyType.STATIC) _wake();
	}

	public function sleep(): Void {
		if (_space != null) return;
		_space = body.space;
		body.space = null;
		_sleep();
	}

	public function groupCollision<T: NapeGroup>(with: T): Signal1<Int> {
		final e: Event1<Int> = createEvent1();
		body.space.listeners.add(new InteractionListener(
			CbEvent.BEGIN, with.sensor ? InteractionType.SENSOR : InteractionType.COLLISION, cbt, with.cbt,
			function(ic: InteractionCallback): Void e.dispatch(ic.int2.id)
		));
		return e;
	}

	public function groupCollisionLost<T: NapeGroup>(with: T): Signal1<Int> {
		final e: Event1<Int> = createEvent1();
		body.space.listeners.add(new InteractionListener(
			CbEvent.END, with.sensor ? InteractionType.SENSOR : InteractionType.COLLISION, cbt, with.cbt,
			function(ic: InteractionCallback): Void e.dispatch(ic.int2.id)
		));
		return e;
	}

	public function collision<T: BodyBase>(with: T): Signal0 {
		final e: Event0 = createEvent0();
		body.space.listeners.add(new InteractionListener(
			CbEvent.BEGIN, body.isBullet ? InteractionType.SENSOR : InteractionType.COLLISION, cbt, with.cbt, function(_) e.dispatch()
		));
		return e;
	}

	public function collisionLost<T: BodyBase>(with: T): Signal0 {
		final e: Event0 = new Event0();
		addListener(new InteractionListener(
			CbEvent.END, body.isBullet ? InteractionType.SENSOR : InteractionType.COLLISION, cbt, with.cbt, function(_) e.dispatch()
		));
		return e;
	}

	public function destroy(): Void {
		if (body == null) return;
		DeltaTime.update >> updateHandler;
		DeltaTime.update >> checkLookAtHandler;
		if (body.space != null) for (l in addedListeners) body.space.listeners.remove(l);
		addedListeners = null;
		for (e in events0) e.destroy();
		events0 = null;
		for (e in events1) e.destroy();
		events1 = null;
		body.cbTypes.remove(cbt);
		cbt = null;
		body.space = null;
		BODYMAP.remove(body.id);
		body = null;
		eDestroy.dispatch();
		destroySignals();
	}

	private function checkLookAtHandler(): Void {
		if (
			(lookAtDirrect == 1 && lookAtTarget <= rotation + MathTools.DEG2RAD * angularVel)
			|| (lookAtDirrect == -1 && lookAtTarget >= rotation + MathTools.DEG2RAD * angularVel)
		) {
			angularVel = 0;
			rotation = lookAtTarget;
			DeltaTime.update >> checkLookAtHandler;
		}
	}

	private function addListener<T: Listener>(l: T): Void {
		addedListeners.push(l);
		body.space.listeners.add(l);
	}

	private function createEvent0(): Event0 {
		final e: Event0 = new Event0();
		events0.push(e);
		return e;
	}

	private function createEvent1(): Event1<Int> {
		final e: Event1<Int> = new Event1<Int>();
		events1.push(e);
		return e;
	}

	@:abstract private function init(): Void;

	private function updateHandler(): Void {
		ePos.dispatch(body.position.x - anchor.x, body.position.y - anchor.y);
		eRotation.dispatch(body.rotation);
		if (limits == null) return;
		final mx: Float = body.bounds.width * 2;
		final my: Float = body.bounds.height * 2;
		if (
			body.position.x < limits.x - mx || body.position.x > limits.width + mx || body.position.y < limits.y - my
			|| body.position.y > limits.height + my
		)
			eOut.dispatch();
	}

	private function wakeHandler(_: BodyCallback): Void {
		DeltaTime.update < _wake;
	}

	private function _wake(): Void {
		DeltaTime.update << updateHandler;
	}

	private function sleepHandler(_: BodyCallback): Void {
		DeltaTime.update < _sleep;
	}

	private function _sleep(): Void {
		DeltaTime.update >> updateHandler;
	}

}
