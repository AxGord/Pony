package pony.events;

/**
 * SignalControllerInner1
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety(Strict) class SignalControllerInner1<T1> {

	public var signal(default, null): Signal1<T1>;
	@:nullSafety(Off) public var listener(default, null): Listener1<T1>;

	public var stop: Bool = false;

	public inline function new(signal: Signal1<T1>) {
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
