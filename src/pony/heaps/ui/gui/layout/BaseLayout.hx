package pony.heaps.ui.gui.layout;

import h2d.Mask;
import h2d.Object;
import h2d.RenderContext;
import h2d.Text;
import h2d.col.Bounds;
import pony.geom.IWH;
import pony.geom.Point;
import pony.magic.HasLink;
import pony.magic.HasSignal;
import pony.ui.gui.BaseLayoutCore;

/**
 * BaseLayout
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety(Strict) class BaseLayout<T: BaseLayoutCore<Object>> extends Object implements IWH implements HasLink implements HasSignal {

	public var layout(default, null): T;

	public var size(get, never): Point<Float>;

	@:bindable public var wh: Point<Float> = new Point<Float>(0, 0);

	public var w(link, set): Float = wh.x;
	public var h(link, set): Float = wh.y;

	@:bindable public var flipx: Bool = false;
	@:bindable public var flipy: Bool = false;
	public var mask: Bool;

	public function new(layout: T, mask: Bool = false) {
		super();
		this.layout = layout;
		this.mask = mask;
		layout.getSize = _getSize;
		layout.getSizeMod = getSizeMod;
		layout.setXpos = setXpos;
		layout.setYpos = setYpos;
	}

	private inline function get_size(): Point<Float> {
		return visible ? layout.size : new Point<Float>(0, 0);
	}

	public function set_w(v: Float): Float {
		if (v != wh.x) wh = new Point(v, wh.y);
		return v;
	}

	public function set_h(v: Float): Float {
		if (v != wh.y) wh = new Point(wh.x, v);
		return v;
	}

	public inline function add(obj: Object): Void {
		addChild(obj);
		if (canAdd(obj)) layout.add(obj);
	}

	public inline function addAt(obj: Object, index: Int): Void {
		addChildAt(obj, index);
		if (canAdd(obj)) layout.addAt(obj, index);
	}

	public inline function addToBegin(obj: Object): Void {
		addChildAt(obj, 0);
		if (canAdd(obj)) layout.addToBegin(obj);
	}

	public inline function rm(obj: Object): Void {
		removeChild(obj);
		layout.remove(obj);
	}

	public inline function clear(): Void {
		removeChildren();
		layout.removeAll();
	}

	public inline function show(): Void visible = true;
	public inline function hide(): Void visible = false;
	public function wait(cb: Void -> Void): Void layout.wait(cb);

	public function destroyIWH(): Void {
		layout.destroy();
		@:nullSafety(Off) layout = null;
	}

	override private function drawRec(ctx: RenderContext): Void {
		if (mask) Mask.maskWith(ctx, this, Std.int(w), Std.int(h), 0, 0);
		super.drawRec(ctx);
		if (mask) Mask.unmask(ctx);
	}

	private function setXpos(obj: Object, v: Float): Void obj.x = v;
	private function setYpos(obj: Object, v: Float): Void obj.y = v;

	private function _getSize(o: Object): Point<Float> {
		// A text's bounds are the ink of the string it holds right now — measure its box instead.
		if (Std.isOfType(o, Text)) return GUIUtils.textSize(cast o);
		final b: Bounds = o.getBounds(this);
		return new Point(b.width, b.height);
	}

	private static inline function canAdd(obj: Object): Bool {
		return #if (haxe_ver >= 4.10) !Std.isOfType(obj, Repeat) #else !Std.is(obj, Repeat) #end;
	}

	private static function getSizeMod(o: Object, p: Point<Float>): Point<Float> {
		return new Point(p.x * o.scaleX, p.y * o.scaleY);
	}

}
