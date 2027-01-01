package pony.physics.nape;

import haxe.io.Bytes;
import haxe.io.BytesOutput;
import nape.phys.Body;
import nape.phys.BodyType;
import nape.shape.Circle;
import nape.shape.Polygon;
import nape.space.Space;
import pony.geom.Point;
import pony.geom.Rect;

/**
 * BodyCircle
 * @author AxGord <axgord@gmail.com>
 */
class BodyCircle extends BodyBase {

	public var radius(default, null): Float;

	public function new(
		r: Float, ?pos: Point<Float>, space: Space, ?limits: Rect<Float>, isStatic: Bool = false, isBullet: Bool = false, ?group: NapeGroup
	) {
		radius = r;
		super(pos, space, limits, isStatic, isBullet, group);
	}

	override public function getCacheId(): Bytes {
		final b: BytesOutput = new BytesOutput();
		b.writeByte(0x03); // shape code
		b.writeInt32(Std.int(radius * 1000));
		return b.getBytes();
	}

	#if (haxe_ver < 4.2) override #end
	private function init(): Void {
		final sh: Circle = new Circle(radius, material);
		sh.sensorEnabled = body.isBullet;
		body.shapes.add(sh);
	}

}
