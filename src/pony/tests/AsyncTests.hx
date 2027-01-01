package pony.tests;

import haxe.Log;
import haxe.PosInfos;

using pony.Tools;

/**
 * AsyncTests
 * @author DIS
 * @author AxGord
 */
class AsyncTests {

	public static var isRead(default, null): Map<Int, Bool>;

	private static inline final counter: Int = 0;
	private static final assertList: List<{ a: Dynamic, b: Dynamic, pos: PosInfos }> = new List();
	private static final dec: String = '----------';

	private static var testCount: Int = 0;
	private static var complite: Bool = false;

	private static final waitList: List<{ it: IntIterator, cb: Void -> Void }> = new List<{ it: IntIterator, cb: Void -> Void }>();

	private static var lock: Bool;

	private static function check(): Void {
		for (e in assertList) if (e.a != e.b) throw 'Expected ${e.a} but was ${e.b} (${e.pos.fileName}:${e.pos.lineNumber})';
		complite = true;
	}

	public static inline function equals<T>(a: T, b: T, ?infos: PosInfos): Void {
		assertList.push({ a: a, b: b, pos: infos });
	}

	public static function init(count: Int): Void {
		if (testCount != 0) throw 'Second init';
		Log.trace('$dec Begin tests ($count) $dec');
		testCount = count;
		isRead = [ for (i in 0...count) i => false ];
	}

	public static function setFlag(n: Int, ?infos: PosInfos): Void {
		#if cs
		pony.cs.Synchro.lock(isRead, function() {
		#end
		// trace(counter++);
		if (n >= testCount || n < 0) throw 'Wrong test number';
		if (isRead[n]) throw 'Double complite';
		Log.trace('$dec Test #$n finished $dec', infos);
		isRead[n] = true;
		if (lock) {
			trace('Locked call');
			return;
		}
		lock = true;
		checkWaitList();
		for (e in isRead) if (!e) {
			lock = false;
			return;
		}
		check();
		#if cs
		});
		#end
	}

	public static function finish(?infos: PosInfos): Void {
		if (!complite) throw 'Tests not complited: ' + {
			final a: Array<Int> = [ for (k in isRead.keys()) if (!isRead[k]) k ];
			a;
		};
		Log.trace('$dec All tests finished $dec', infos);
	}

	public static function wait(it: IntIterator, cb: Void -> Void): Void {
		if (checkWait(it))
			cb();
		else
			waitList.push({ it: it, cb: cb });
	}

	private static function checkWait(it: IntIterator): Bool {
		for (i in it.copy()) if (!isRead[i]) return false;
		return true;
	}

	private static function checkWaitList(): Void {
		for (e in waitList) if (checkWait(e.it)) {
			e.cb();
			waitList.remove(e);
		}
	}

}
