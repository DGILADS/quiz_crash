class Meteor {
  double speed;
  double x;
  double y;
  int phase;
  bool hasCollided;

  Meteor({
    this.speed = 50,
    this.x = 0,
    this.y = -50,
    this.phase = 1,
    this.hasCollided = false,
  });

  void reset() {
    y = -50;
    hasCollided = false;
  }
}
