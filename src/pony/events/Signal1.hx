package pony.events;

import haxe.Log;
import haxe.PosInfos;
import pony.Priority;
import pony.events.Listener1;

/**
 * Signal1
 * @author AxGord <axgord@gmail.com>
 */
@SuppressWarnings('checkstyle:MagicNumber')
@:forward(empty, min, max, change, getPriority, exists, existsArray)
@:nullSafety(Strict) abstract Signal1<T1>(Priority<Listener1<T1>>) from Event1<T1> from Priority<Listener1<T1>> {

	public function add(e: Listener1<T1>, priority: Int = 0): Signal1<T1> {
		final ev: Null<Priority<Any>> = e.event;
		if (ev != null) {
			@:privateAccess ev.onLost.directAdd(this.changeReals);
			@:privateAccess ev.onTake.directAdd(this.changeReals);
		}
		return this.add(e, priority);
	}

	private inline function directAdd(e: Listener1<T1>): Signal1<T1> return this.add(e);

	public function remove(e: Listener1<T1>): Bool {
		unlistenSubChange(e);
		return this.remove(e);
	}

	private inline function directRemove(e: Listener1<T1>): Bool return this.remove(e);

	public inline function clear(): Signal1<T1> {
		for (e in this.data) unlistenSubChange(e);
		return this.clear();
	}

	private inline function unlistenSubChange(l: Listener1<T1>): Void {
		final e: Null<Priority<Any>> = l.event;
		if (e == null) return;
		@:privateAccess e.onLost.directRemove(this.changeReals);
		@:privateAccess e.onTake.directRemove(this.changeReals);
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function once(e: Listener1<T1>, priority: Int = 0): Signal1<T1> {
		e.once = true;
		return add(e, priority);
	}

	@:op(A << B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function op_add(listener: Listener1<T1>): Signal1<T1> return add(listener);

	@:op(A < B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function once_op(listener: Listener1<T1>): Signal1<T1> return once(listener);

	@:op(A >> B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function remove_op(listener: Listener1<T1>): Bool return remove(listener);

	public function sub(a1: T1, priority: Int = 0, once: Bool = false): Signal0 {
		for (e in this) switch e.listener {
			case LSub(sig, val) if (val == a1):
				this.brk();
				return sig;
			case _:
		}
		final s: Event0 = new Event0();
		add({ once: once, listener: LSub(s, a1) }, priority);
		return s;
	}

	@:op(A - B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function sub_op(a1: T1): Signal0 return sub(a1);

	@SuppressWarnings('checkstyle:InnerAssignment')
	@:op(A -= B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function removeSub(a1: T1): Bool return this.remove({ once: false, listener: LSub(cast null, a1) });

	public function bind1<T2>(a1: T2, priority: Int = 0, once: Bool = false): Signal2<T1, T2> {
		for (e in this) switch e.listener {
			case LBind1(sig, val) if (val == a1):
				this.brk();
				return cast sig;
			case _:
		}
		final s = new Event2();
		add({ once: once, listener: LBind1(s, a1) }, priority);
		return s;
	}

	@:op(A + B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function bind1_op<T2>(a1: T2): Signal2<T1, T2> return bind1(a1);

	@:op(A * B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function bind1Once_op<T2>(a1: T2): Signal2<T1, T2> return bind1(a1, 0, true);

	public function not(a1: T1, priority: Int = 0, once: Bool = false): Signal1<T1> {
		for (e in this) switch e.listener {
			case LNot(sig, val) if (val == a1):
				this.brk();
				return sig;
			case _:
		}
		final s = new Event1();
		add({ once: once, listener: LNot(s, a1) }, priority);
		return s;
	}

	@:op(A / B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function not_op(a1: T1): Signal1<T1> return not(a1);

	@:op(A % B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function not_op0(a1: T1): Signal0 return not(a1);

	@SuppressWarnings('checkstyle:InnerAssignment')
	@:op(A /= B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function removeNot(a1: T1): Bool return this.remove({ once: false, listener: LNot(cast null, a1) });

	@:from #if (haxe_ver >= 4.2) extern #else @:extern #end
	private static inline function signal2<T1, T2>(s: Signal2<T1, T2>): Signal1<T1> return cast s;

	@:op(A || B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function or(s: Signal1<T1>): Signal1<T1> {
		final ns = new Event1();
		add(ns);
		s.add(ns);
		return ns;
	}

	@:op(A | B) #if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function orOnce(s: Signal1<T1>): Signal1<T1> {
		final ns = new Event1();
		once(ns);
		s.once(ns);
		return ns;
	}

	@:op(A & B) public function andOnce<T2>(s: Signal1<T2>): Signal2<T1, T2> {
		final ns: Event2<T1, T2> = new Event2<T1, T2>();
		var listener1: Listener1<T1> = cast null;
		var listener2: Listener1<T2> = cast null;
		listener1 = {
			once: true,
			listener: Listener1.Listener1Type.LFunction1(function(a: T1) {
				s.remove(listener2);
				s.add({ once: true, listener: Listener1.Listener1Type.LFunction1(ns.dispatch.bind(a)) });
			})
		};
		listener2 = {
			once: true,
			listener: Listener1.Listener1Type.LFunction1(function(b: T2) {
				remove(listener1);
				add({ once: true, listener: Listener1.Listener1Type.LFunction1(ns.dispatch.bind(_, b)) });
			})
		};
		add(listener1);
		s.add(listener2);
		return ns;
	}

	@:op(A && B) public function and<T2>(s: Signal1<T2>): Signal2<T1, T2> {
		final ns: Event2<T1, T2> = new Event2<T1, T2>();
		var start: Void -> Void = cast null;
		var listener1: Listener1<T1> = cast null;
		var listener2: Listener1<T2> = cast null;
		listener1 = function(a) {
			s.remove(listener2);
			s.once(ns.dispatch.bind(a));
			s.once(start);
		}
		listener2 = function(b) {
			remove(listener1);
			once(ns.dispatch.bind(_, b));
			once(start);
		}
		start = function() {
			once(listener1);
			s.once(listener2);
		}
		start();
		return ns;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function convert0(f: Event0 -> T1 -> Void): Signal0 {
		final ns: Event0 = new Event0();
		add({ once: false, listener: Listener1.Listener1Type.LFunction1(f.bind(ns)) });
		return ns;
	}

	#if pony_experimental

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function convert1<ST1>(f: Event1<ST1> -> T1 -> Void): Pair<Signal1<ST1>, () -> Void> {
		final event: Event1<ST1> = new Event1<ST1>();
		final listener: Listener1<T1> = { once: false, listener: Listener1.Listener1Type.LFunction1(f.bind(event)) };
		function listen(): Void add(listener);
		function unlisten(): Void remove(listener);
		event.onTake << listen;
		event.onLost << unlisten;
		if (!this.empty) listen();
		return new Pair(event, function(): Void {
			unlisten();
			event.onTake >> listen;
			event.onLost >> unlisten;
			event.destroy();
		});
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function mod1<ST1>(f: T1 -> ST1): Pair<Signal1<ST1>, () -> Void> {
		return convert1((event: Event1<ST1>, v1: T1) -> event.dispatch(f(v1)));
	}

	#else

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function convert1<ST1>(f: Event1<ST1> -> T1 -> Void): Signal1<ST1> {
		final ns = new Event1();
		add({ once: false, listener: Listener1.Listener1Type.LFunction1(f.bind(ns)) });
		return ns;
	}
	#end

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function convert2<ST1, ST2>(f: Event2<ST1, ST2> -> T1 -> Void): Signal2<ST1, ST2> {
		final ns = new Event2();
		add({ once: false, listener: Listener1.Listener1Type.LFunction1(f.bind(ns)) });
		return ns;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function join(s: Signal1<T1>): Signal1<T1> {
		add({ once: false, listener: LEvent1((untyped s: Event1<T1>), true) });
		s.add({ once: false, listener: LEvent1((this: Event1<T1>), true) });
		return this;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function unjoin(s: Signal1<T1>): Signal1<T1> {
		remove((untyped s: Event1<T1>));
		s.remove((this: Event1<T1>));
		return this;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public inline function trace(?message: String, priority: Int = 0, ?pos: PosInfos): Void {
		this.add(function() Log.trace(message, pos), priority);
	}

}
