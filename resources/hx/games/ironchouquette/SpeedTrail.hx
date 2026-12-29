package ironchouquette;

typedef SpeedBlob = {x:Float, y:Float, ray:Float, power:Float, age:Int};

/**
	Where the SPEED weapon hurts: one circle left by the hero at each step, that goes down with the plasma layer 0 (where
	the aura is drawn). The original read the colour of the plasma under each bad instead: the aura hurt only once its
	green had faded to 0 (nearly never around the hero below 5 bonuses), and the missile trails, white, cancelled it.
	Nothing here reads the picture, nor the other way round.
**/
class SpeedTrail {
	// BALANCE
	// damage of the aura by step, for `level` bonuses: BASE + level * BY_LEVEL (5 bonuses: as much as in the original)
	static var DAMAGE_BASE = 0.07;
	static var DAMAGE_BY_LEVEL = 0.25;
	// steps during which a circle is the aura itself, then what is left of its damage at the start of the trail, fading
	// to nothing at LIFE
	static var AURA_STEPS = 2;
	static var TRAIL_COEF = 0.5;
	static var LIFE = 40;
	// part of the ray of the picture that hurts (its edge can hardly be seen)
	static var RAY_COEF = 0.7;

	// ray of mcSpeed at 100%
	static var PICTURE_RAY = KadoKadeoManager.I(15);

	// oldest first
	var blobs:Array<SpeedBlob> = [];

	public function new() {}

	/** Scale (%) of the picture of the aura. **/
	public static function auraScale(level:Int):Float {
		return (120 + level * 40) * 2;
	}

	/** Called at each step, before the hero moves: `scroll` in pixels of the game. **/
	public function step(on:Bool, scroll:Float) {
		if (!on) {
			if (blobs.length > 0)
				blobs = [];
			return;
		}
		var i = 0;
		while (i < blobs.length) {
			var b = blobs[i];
			b.age++;
			b.y += scroll;
			if (b.age >= LIFE || b.y - b.ray > Cs.mch)
				blobs.splice(i, 1);
			else
				i++;
		}
	}

	public function add(x:Float, y:Float, level:Int) {
		blobs.push({
			x: x,
			y: y,
			ray: PICTURE_RAY * auraScale(level) / 100 * RAY_COEF,
			power: DAMAGE_BASE + level * DAMAGE_BY_LEVEL,
			age: 0
		});
	}

	/** Damage by step to a bad: the one of the most recent circle that touches it, 0 when there is none. **/
	public function damageTo(b:Bads):Float {
		var i = blobs.length;
		while (--i >= 0) {
			var o = blobs[i];
			var dx = Math.abs(o.x - b.x), dy = Math.abs(o.y - b.y), ray = o.ray;
			if (b.rect != null) {
				dx = Math.max(0, dx - b.rect.rw);
				dy = Math.max(0, dy - b.rect.rh);
			} else
				ray += b.ray;
			if (dx * dx + dy * dy < ray * ray)
				return o.age < AURA_STEPS ? o.power : o.power * TRAIL_COEF * (1 - o.age / LIFE);
		}
		return 0;
	}
}
