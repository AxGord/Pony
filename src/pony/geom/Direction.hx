package pony.geom;

/**
 * Directions
 * @author AxGord <axgord@gmail.com>
 */
abstract Directions(UInt) from UInt to UInt {

	@:to(String) public static function toString(v: UInt): String {
		final r: Array<String> = [];
		if ((v & Up) != 0) r.push(Up);
		if ((v & Down) != 0) r.push(Down);
		if ((v & Left) != 0) r.push(Left);
		if ((v & Right) != 0) r.push(Right);
		return r.join(' | ');
	}

}

/**
 * DirectionContainer
 * @author AxGord <axgord@gmail.com>
 */
typedef DirectionContainer<T> = { left: T, right: T, up: T, down: T }

/**
 * Direction
 * @author AxGord <axgord@gmail.com>
 */
#if (haxe_ver >= 4.2) enum #else @:enum #end
abstract Direction(Int) from Int to Int {

	final Undefined = 0;
	final Left = 1 << 0;
	final Right = 1 << 1;
	final Up = 1 << 2;
	final Down = 1 << 3;

	@:to(String) public function toString(): String {
		return switch this {
			case Undefined: 'Undefined';
			case Left: 'Left';
			case Right: 'Right';
			case Up: 'Up';
			case Down: 'Down';
			case _: throw 'Error';
		}
	}

}
