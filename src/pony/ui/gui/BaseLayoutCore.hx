package pony.ui.gui;

import pony.events.Signal0;
import pony.geom.IWH;
import pony.geom.Point;
import pony.magic.Declarator;
import pony.magic.HasSignal;
import pony.time.DeltaTime;

/**
 * BaseLayoutCore
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety(Strict) class BaseLayoutCore<T> implements Declarator implements HasSignal implements IWH {

	public var objects(default, null): Array<T> = [];

	public var size(get, never): Point<Float>;

	public var tasks: Tasks;

	private var ready: Bool = false;
	private var _w: Float = 0;
	private var _h: Float = 0;
	private var _needUpdate: Bool = false;
	@:auto private var onReady: Signal0;

	public function new() {
		tasks = new Tasks(tasksReady);
	}

	private function get_size(): Point<Float> return new Point(_w, _h);

	public inline function add(o: T): Void {
		objects.push(o);
		addWait(o);
	}

	public inline function addAt(o: T, index: Int): Void {
		objects.insert(index, o);
		addWait(o);
	}

	public inline function remove(o: T): Void {
		objects.remove(o);
		needUpdate();
	}

	public inline function removeAll(): Void objects = [];

	public inline function addToBegin(o: T): Void {
		objects.unshift(o);
		addWait(o);
	}

	public function needUpdate(): Void {
		if (objects == null || _needUpdate) return;
		_needUpdate = true;
		tasks.add();
		DeltaTime.fixedUpdate < endUpdate;
	}

	public dynamic function load(o: T): Void {}
	public dynamic function destroyChild(o: T): Void {}
	public dynamic function getSize(o: T): Point<Float> return throw 'Unknown type';
	public dynamic function getSizeMod(o: T, p: Point<Float>): Point<Float> return p;
	public dynamic function setXpos(o: T, v: Float): Void {}
	public dynamic function setYpos(o: T, v: Float): Void {}

	public function wait(cb: Void -> Void): Void {
		if (objects == null) return;
		if (ready) {
			cb();
		} else if (tasks.ready) {
			tasksReady();
			cb();
		} else {
			onReady < cb;
		}
	}

	public function update(): Void {}

	public function destroy(): Void {
		for (o in objects) {
			#if (haxe_ver >= 4.10)
			if (Std.isOfType(o, IWH))
			#else
			if (Std.is(o, IWH))
			#end
			cast(o, IWH).destroyIWH();
			else destroyChild(o);
		}
		@:nullSafety(Off) objects = null;

		DeltaTime.fixedUpdate >> endUpdate;
		destroySignals();
		@:nullSafety(Off) tasks = null;
	}

	public function destroyIWH(): Void destroy();

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function getObjSize(o: T): Point<Float> {
		return getSizeMod(
			o, #if (haxe_ver >= 4.10)
				Std.isOfType(o, IWH)
			#else
				Std.is(o, IWH)
			#end
				? cast(o, IWH).size : getSize(o)
		);
	}

	private function addWait(o: T): Void {
		#if (haxe_ver >= 4.10)
		if (Std.isOfType(o, IWH)) {
		#else
		if (Std.is(o, IWH)) {
		#end
			tasks.add();
			cast(o, IWH).wait(tasks.end);
		}
		else load(o);
		needUpdate();
	}

	private function endUpdate(): Void {
		if (objects == null) return;
		tasks.end();
		_needUpdate = false;
	}

	private function tasksReady(): Void {
		if (objects == null) return;
		if (ready) {
			update();
		} else {
			ready = true;
			update();
			eReady.dispatch();
			eReady.destroy();
		}
	}

}
