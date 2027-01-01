package pony.ui;

import pony.time.DT;
import pony.time.DTimer;
import pony.time.ITimer;
import pony.time.Time;

/**
 * Presser
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety class Presser {

	public static inline final useDeltaTime: Bool = true;
	public static inline final pressFirstDelay: Time = 500;
	public static inline final pressDelay: Time = 200;

	private var firstTimer: Null<ITimer<Dynamic>>;
	private var secondTimer: Null<ITimer<Dynamic>>;
	private var callBack: Void -> Void;

	public function new(callBack: Void -> Void) {
		this.callBack = callBack;
		if (useDeltaTime) {
			firstTimer = DTimer.fixedDelay(pressFirstDelay, firstTickDelta);
		} else {
			#if (!neko || munit)
			firstTimer = pony.time.Timer.delay(pressFirstDelay, firstTickClassic);
			#end
		}
	}

	public function destroy(): Void {
		if (firstTimer != null) {
			firstTimer.destroy();
			firstTimer = null;
		}
		if (secondTimer != null) {
			secondTimer.destroy();
			secondTimer = null;
		}
		@:nullSafety(Off) callBack = null;
	}

	private function firstTickDelta(dt: DT): Void {
		firstTimer = null;
		secondTimer = DTimer.fixedRepeat(pressDelay, callBack, dt);
		callBack();
	}

	#if (!neko || munit)

	private function firstTickClassic(): Void {
		firstTimer = null;
		secondTimer = pony.time.Timer.repeat(pressDelay, callBack);
		callBack();
	}
	#end

}
