package pony.pixi;

import js.Browser;
import pixi.core.display.DisplayObject;
import pixi.core.renderers.canvas.CanvasRenderer;
import pixi.core.sprites.Sprite;
import pixi.core.textures.Texture;
import pony.JsTools;
import pony.geom.Point;
import pony.time.DeltaTime;

/**
 * CanvasSprite
 * @author AxGord <axgord@gmail.com>
 */
class CanvasSprite extends Sprite {

	private final sourse: Sprite;
	private final size: Point<Int>;
	private final offset: Point<Int>;

	public function new(sourse: Sprite, size: Point<Int>, ?offset: Point<Int>) {
		super();
		this.size = size;
		this.sourse = sourse;
		this.offset = offset;
		if (JsTools.agent == IE) {
			addChild(sourse);
			return;
		}
		if (offset == null) return;
		sourse.x = offset.x;
		sourse.y = offset.y;
	}

	public function needRenderer(): Void if (JsTools.agent != IE) DeltaTime.fixedUpdate < render;

	private function render(): Void {
		if (children.length > 0) {
			final sp: DisplayObject = children[0];
			removeChildAt(0);
			sp.destroy(true);
		}
		addChild(sourse);

		final renderer: CanvasRenderer = new CanvasRenderer(size.x, size.y);
		renderer.transparent = true;
		renderer.render(this);

		removeChildAt(0);
		final result: Sprite = new Sprite(Texture.fromCanvas(renderer.view));
		if (offset != null) {
			result.x = -offset.x;
			result.y = -offset.y;
		}
		addChild(result);
		renderer.destroy();
	}

}
