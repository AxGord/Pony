package pony.pixi.ui;

import pixi.core.math.shapes.Rectangle;
import pixi.core.renderers.webgl.filters.Filter;
import pixi.core.sprites.Sprite;
import pixi.filters.colormatrix.ColorMatrixFilter;
import pony.geom.IWH;
import pony.geom.Point;
import pony.ui.gui.ButtonCore;
import pony.ui.touch.Touchable;

/**
 * AutoButton
 * @author AxGord <axgord@gmail.com>
 */
class AutoButton extends Sprite implements IWH {

	private static var GRAY_FILTER: Array<Filter>;
	private static var LIGHT_FILTER: Array<Filter>;
	private static var DARK_FILTER: Array<Filter>;

	public var core(default, null): ButtonCore;

	public var size(get, never): Point<Float>;

	private final _size: Point<Float>;
	private final img: Sprite;

	public function new(s: Sprite) {
		super();
		s.pivot.set(s.width / 2, s.height / 2);
		s.position = s.pivot;
		addChild(img = s);
		_size = new Point<Float>(s.width, s.height);
		hitArea = new Rectangle(0, 0, s.width, s.height);
		core = new ButtonCore(new Touchable(this));
		core.onVisual << visualHandler;
	}

	private inline function get_size(): Point<Float> return _size;
	public function wait(cb: Void -> Void): Void cb();
	public function destroyIWH(): Void destroy();

	private function visualHandler(mode: Int, state: ButtonState): Void {
		if (mode == 1) {
			buttonMode = false;
			img.filters = GRAY_FILTER;
		} else {
			buttonMode = true;
			switch state {
				case ButtonState.Default:
					img.filters = null;
					img.scale.set(1);
				case ButtonState.Focus, ButtonState.Leave:
					img.filters = LIGHT_FILTER;
					img.scale.set(1.05);
				case ButtonState.Press:
					img.filters = DARK_FILTER;
					img.scale.set(0.95);
			}
		}
	}

	private static function __init__(): Void {
		final f: ColorMatrixFilter = new ColorMatrixFilter();
		f.kodachrome(true);
		LIGHT_FILTER = [f];
		final colorMatrixFilter: ColorMatrixFilter = new ColorMatrixFilter();
		colorMatrixFilter.desaturate(true);
		GRAY_FILTER = [colorMatrixFilter];
		final colorMatrixFilter: ColorMatrixFilter = new ColorMatrixFilter();
		colorMatrixFilter.vintage(true);
		DARK_FILTER = [colorMatrixFilter];
	}

}
