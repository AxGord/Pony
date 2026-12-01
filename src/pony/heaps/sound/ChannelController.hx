package pony.heaps.sound;

import hxd.snd.Channel;
import hxd.snd.Effect;
import pony.events.Signal1;
import pony.magic.HasLink;
import pony.magic.HasSignal;
import pony.time.DTimer;
import pony.time.Time;
import pony.time.TimeInterval;

/**
 * ChannelController
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety(Strict) class ChannelController implements HasSignal implements HasLink {

	private static inline final END_OFFSET: Int = 64;

	public var pause(default, set): Bool = false;
	public var loop(default, null): Bool = false;

	public var mute(link, link): Bool = channel.mute;
	public var effects(link, link): Array<Effect> = channel.effects;
	public var timeLeft(link, never): Time = timer.time.max - timer.currentTime;

	@:auto public var onComplete: Signal1<ChannelController>;

	private final timer: DTimer = DTimer.createFixedTimer(0);
	private final channel: Channel;

	private var completed: Bool = true;

	public function new(channel: Channel) {
		this.channel = channel;
		timer.complete << completeHandler;
	}

	private function set_pause(value: Bool): Bool {
		if (!completed) {
			pause = value;
			channel.pause = value;
			if (value) {
				timer.stop();
			} else {
				if (loop) {
					start();
					timer.reset();
				}
				timer.start();
			}
		}
		return value;
	}

	public inline function equal(pos: TimeInterval): Bool return !completed && timer.time.min == pos.min && timer.time.max == getMax(pos);

	public inline function addEffect<T: Effect>(e: T): T return channel.addEffect(e);

	public inline function getEffect<T: Effect>(etype: Class<T>): T return channel.getEffect(etype);

	public inline function removeEffect(e: Effect): Void channel.removeEffect(e);

	public function play(pos: TimeInterval, loop: Bool, volume: Float): Void {
		completed = false;
		this.loop = loop;
		timer.time = TimeInterval.create(pos.min, getMax(pos));
		timer.repeatCount = loop ? -1 : 0;
		if (!loop) start();
		channel.volume = volume;
		timer.reset();
		pause = false;
	}

	public function stop(): Void {
		completed = true;
		timer.stop();
		channel.pause = true;
		eComplete.dispatch(this);
	}

	private inline function start(): Void channel.position = timer.time.min.totalMs / 1000;

	private inline function getMax(pos: TimeInterval): Int return (pos.max == 0 ? Std.int(channel.duration * 1000) : pos.max) - END_OFFSET;

	private function completeHandler(): Void {
		if (timer.repeatCount == 0)
			stop();
		else
			start();
	}

}
