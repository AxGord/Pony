package;

import haxe.io.BytesInput;
import haxe.io.BytesOutput;
import massive.munit.Assert;
import massive.munit.util.Timer;

using pony.Tools;
using pony.text.TextTools;
using pony.math.MathTools;

enum A {
	E2(t: Int);
	E3(o: Dynamic);
}

enum B {
	E;
}

class N {}

interface IA {}
interface IB {}

private class OwnTest1 {}

private class OwnTest2 {}

private class OwnTest3 extends OwnTest1 {}

class ToolsTest {

	@Test public function explode(): Void {
		Assert.isTrue('1-2 3 - 4'.explode(['-', ' ']).equal(['1', '2', '3', '4']));
	}

	@Test public function mask(): Void {
		final number: Float = 54.7;
		Assert.areEqual(number.toFixed('   ,00'), ' 54,70');
	}

	@Test public function equal(): Void {
		Assert.isFalse(2.equal(3));
		Assert.isFalse(Tools.equal(null, 'a'));
		Assert.isFalse('a'.equal(null));
		Assert.isFalse(true.equal(false));
		Assert.isTrue(false.equal(false));
		Assert.isFalse(({}).equal(false));
		Assert.isTrue([1, 2].equal([1, 2]));
		Assert.isFalse(Date.now().equal(false));
		// Assert.isFalse(Tools.equal(Date.now, false));
		// Assert.isTrue(Date.now.equal(Date.now));
		Assert.isFalse(Tools.equal(() -> {}, false));
		Assert.isTrue(E2(1).equal(E2(1)));
		Assert.isTrue(E3({ b: 1 }).equal(E3({ b: 1 }), 5));
		Assert.isFalse(E3({ b: 1 }).equal(E2(0), 5));

		Assert.isTrue(Tools.equal({ a: 1, b: { c: 1 }, d: {} }, { a: 1, b: { c: 1 }, d: {} }, 5));
		Assert.isFalse(Tools.equal({ a: 1, b: { c: 1 }, d: {} }, { a: 1, b: { c: 1 }, d: { e: 3 } }, 5));

		Assert.isTrue(Tools.equal([[[1]]], [[[1]]], 5));

		Assert.isFalse(Tools.equal([1], [1, 2]));

		final o = { b: {} };
		o.b = o;
		final p = { b: {} };
		p.b = p;
		Assert.isFalse(Tools.equal(o, p, 5)); // tada

		Assert.isFalse(Tools.equal(ToolsTest, N));
		Assert.isFalse(Tools.equal(IA, IB));
		Assert.isFalse(Tools.equal(A, B));
	}

	@Test public function culture(): Void {
		var v: Float = 5.;
		final target: Float = 20.;
		v = v.cultureTarget(target, 4.3);
		v = v.cultureTarget(target, 4.3);
		v = v.cultureTarget(target, 4.3);
		v = v.cultureTarget(target, 4.3);
		v = v.cultureTarget(target, 4.3);
		v = v.cultureTarget(target, 4.3);
		Assert.areEqual(v, target);
	}

	@Test public function nore(): Void {
		Assert.isTrue([].nore());
		Assert.isTrue(''.nore());
		Assert.isFalse([1].nore());
		Assert.isFalse('1'.nore());
	}

	@Test public function or(): Void {
		var v: String = null;
		Assert.areEqual(v.or('q'), 'q');
		v = 'w';
		Assert.areEqual(v.or('q'), 'w');
	}

	@Test public function with(): Void {
		final o = { x: 4, y: 7 };
		o.with(x = 6, y = 8);
		Assert.areEqual(o.x, 6);
		Assert.areEqual(o.y, 8);
	}

	@Test public function cut(): Void {
		final b1: BytesOutput = new BytesOutput();
		b1.writeByte(1);
		b1.writeByte(0);
		b1.writeByte(1);
		// b1.writeByte(34);
		// b1.writeByte(12);

		final b2: BytesInput = new BytesInput(b1.getBytes());

		final b3 = Tools.cut(b2);
		final bi = b3.bytesInputIterator();
		for (b in b2.bytesInputIterator()) Assert.areEqual(b, bi.next());
	}

	@Test public function setFields(): Void {
		final a = { a: 5, b: { c: 7, d: 8 } };

		final b: Dynamic = { b: { c: 3 } };

		final c: Dynamic = { a: 5, b: { c: 3, d: 8 } };

		a.setFields(b);
		Assert.isTrue(a.equal(c, 2));
	}

	@Test public function parsePrefixObjects(): Void {
		final obj = { 'a_b_c': '1', 'a_f_c': '2', 'f': '3' };
		Assert.isTrue(obj.parsePrefixObjects().equal({ a: { b: { c: '1' }, f: { c: '2' } }, f: '3' }, 3));
	}

	@Test public function convertObject(): Void {
		final a = { a: '1', b: { c: '3' } };
		final b = a.convertObject((a: String) -> Std.parseInt(a));
		Assert.isTrue(b.equal({ a: 1, b: { c: 3 } }, 2));
	}

	@Test public function writeReadStr(): Void {
		final bo: BytesOutput = new BytesOutput();
		bo.writeStr('hello world');
		final bi: BytesInput = new BytesInput(bo.getBytes());
		Assert.areEqual(bi.readStr(), 'hello world');
	}

	@Test public function swap(): Void {
		Assert.isTrue([1, 2, 3, 4].swap(0, 3).equal([4, 2, 3, 1]));
		Assert.isTrue([1, 2, 3, 4].swap(0, 1).equal([2, 1, 3, 4]));
		Assert.isTrue([3, 4].swap(1, 0).equal([4, 3]));
	}

	@Test public function own(): Void {
		Assert.isTrue(OwnTest1.own(OwnTest1));
		Assert.isFalse(OwnTest1.own(OwnTest2));
		Assert.isTrue(OwnTest1.own(OwnTest3));
		Assert.isFalse(OwnTest3.own(OwnTest1));
	}

	@Test public function clone(): Void {
		final a: Array<Dynamic> = ['sdas', { c: 333 }];
		final o = { a: 123, b: a };
		final n = o.clone();
		Assert.areEqual(o.a, n.a);
		Assert.areEqual(o.b[0], n.b[0]);
		Assert.areEqual(o.b[1].c, n.b[1].c);
		// todo: Test enum
	}

	#if !dox
	@Test public function includeFile(): Void {
		Assert.areEqual(TextTools.includeFile('test.txt'), 'Hello world!');
	}
	#end

}
