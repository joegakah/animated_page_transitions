/// Progress of one part of a transition that starts [delay] after the others,
/// where [spread] is the largest delay. Both are fractions of the animation.
double staged(double t, double delay, double spread) =>
    ((t - delay) / (1 - spread)).clamp(0.0, 1.0);
