package pony.events;

/**
 * SignalControllerInner0
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety(Strict) class SignalControllerInner0 {

	public var signal(default, null): Signal0;
	@:nullSafety(Off) public var listener(default, null): Listener0;

	public var stop: Bool = false;

	public inline function new(signal: Signal0) {
		this.signal = signal;
	}

	public inline function remove(): Void {
		signal.remove(listener);
	}

	public inline function destroy(): Void {
		@:nullSafety(Off) {
			signal = null;
			listener = null;
		}
	}

}
