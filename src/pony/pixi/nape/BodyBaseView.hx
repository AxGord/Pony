package pony.pixi.nape;

import haxe.extern.EitherType;
import haxe.io.Bytes;
import pixi.core.display.DisplayObject;
import pixi.core.graphics.Graphics;
import pixi.core.sprites.Sprite;
import pixi.core.textures.RenderTexture;
import pony.Pair;
import pony.events.Signal1;
import pony.geom.Point;
import pony.physics.nape.BodyBase;
import pony.physics.nape.DebugLineStyle;
import pony.pixi.App;

/**
 * BodyBaseView
 * @author AxGord <axgord@gmail.com>
 */
#if (haxe_ver >= 4.2) abstract #end
class BodyBaseView<T: BodyBase> extends Sprite implements pony.magic.HasAbstract implements pony.magic.HasSignal {

	public static var DEBUG_CACHE(default, null): Map<String, Pair<Point<Float>, RenderTexture>> = [];
	public static var LIST(default, null): Map<Int, BodyBaseView<Dynamic>> = [];

	public var core(default, null): T;
	public var debugLines(default, set): DebugLineStyle;

	@:auto public var onOut: Signal1<BodyBaseView<T>>;

	private var debugView: Sprite;

	public function new(core: T) {
		super();
		this.core = core;
		LIST[core.body.id] = this;
		posHandler(core.pos.x, core.pos.y);
		core.onPos << posHandler;
		core.onRotation << rotationHandler;
		core.onOut << out;
		core.onDestroy < destroy.bind(null);
	}

	private function set_debugLines(v: DebugLineStyle): DebugLineStyle {
		if (debugLines != null) {
			removeChild(debugView);
			debugView.destroy();
			debugView = null;
		}
		debugLines = v;
		if (v != null) {
			if (v.pivotColor == null) v.pivotColor = v.color;
			if (v.pivotSize == null) v.pivotSize = v.size;
			final cid: Bytes = core.getCacheId();
			if (cid != null) {
				final cids: String = cid.toHex();
				var ct: Pair<Point<Float>, RenderTexture> = DEBUG_CACHE[cids];
				if (ct == null) {
					final g: Graphics = new Graphics();
					g.lineStyle(v.size, v.color);
					drawDebug(g);
					final p: Point<Float> = new Point(g.x, g.y);
					g.x = v.size;
					g.y = v.size;
					final w: Float = (-p.x + g.width + v.size) * 2;
					final h: Float = (-p.y + g.height + v.size) * 2;
					g.scale.set(2);
					ct = new Pair(p, RenderTexture.create(w, h));
					App.main.app.renderer.render(g, ct.b, true);
					DEBUG_CACHE[cids] = ct;
				}
				debugView = new Sprite(ct.b);
				debugView.scale.set(0.5);
				debugView.position.set(ct.a.x - v.size, ct.a.y - v.size);
				addChild(debugView);
			} else {
				debugView = new Sprite();
				addChild(debugView);
				final g: Graphics = new Graphics();
				debugView.addChild(g);
				g.lineStyle(v.size, v.color);
				drawDebug(g);
				g.cacheAsBitmap = true;
			}
		}
		return v;
	}

	public inline function addView(s: Sprite): Void {
		if (s.parent != null) parent.removeChild(s);
		addChildAt(s, 0);
		s.position.set(-core.anchor.x, -core.anchor.y);
	}

	public inline function addViewAndPos(s: Sprite): Void {
		core.pos = new Point(s.x, s.y);
		addView(s);
	}

	public function scl(x: Float, y: Float): Void {
		scale.set(x, y);
		core.scale(x, y);
	}

	override public function destroy(?options: EitherType<Bool, DestroyOptions>): Void {
		if (core == null) return;
		LIST.remove(core.body.id);
		final c: T = core;
		core = null;
		c.destroy();
		if (debugView != null) {
			removeChild(debugView);
			debugView.destroy();
			debugView = null;
		}
		destroySignals();
		super.destroy(options);
	}

	private function out(): Void eOut.dispatch(this);
	@:abstract private function drawDebug(g: Graphics): Void;

	private function posHandler(px: Float, py: Float): Void {
		position.set(px + core.anchor.x, py + core.anchor.y);
	}

	private function rotationHandler(r: Float): Void {
		rotation = r;
	}

	public static function clearCache(): Void {
		for (e in DEBUG_CACHE) e.b.destroy();
		DEBUG_CACHE = [];
	}

}
