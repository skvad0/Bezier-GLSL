float Circle(vec2 p, vec2 c) {
    float distance = length(p - c);
    return smoothstep(fwidth(distance), 0.0, distance - 0.02);
}

float Line(vec2 p, vec2 a, vec2 b) {
    vec2 pointToA = p - a;
    vec2 lineDirection = b - a;
    float t = clamp(dot(pointToA, lineDirection) / dot(lineDirection, lineDirection), 0.0, 1.0);
    vec2 closestPoint = a + lineDirection * t;
    float distance = length(closestPoint - p);
    return smoothstep(fwidth(distance), 0.0, distance - 0.001);
}

vec2 Bezier(vec2 a, vec2 b, vec2 c, float t) {
    return mix(mix(a, c, t), mix(c, b, t), t);
}

vec2 GetNormalizedUV(vec2 fragCoord) {
    return (fragCoord - iResolution.xy * 0.5) / iResolution.x;
}

float GetAnimationParameter() {
    return sin(iTime) * 0.5 + 0.5;
}

void GetBezierControlPoints(out vec2 pointA, out vec2 pointB, out vec2 pointC) {
    pointA = vec2(-0.4, -0.2);
    pointB = vec2(0.4, 0.2);
    pointC = (iMouse.xy - iResolution.xy * 0.5) / iResolution.x;
}

void GetConstructionPoints(vec2 pointA, vec2 pointB, vec2 pointC, float animationParam,
                          out vec2 intermediateAC, out vec2 intermediateCB, out vec2 finalPoint) {
    intermediateAC = mix(pointA, pointC, animationParam);
    intermediateCB = mix(pointC, pointB, animationParam);
    finalPoint = mix(intermediateAC, intermediateCB, animationParam);
}

vec3 RenderControlPoints(vec2 uv, vec2 pointA, vec2 pointB, vec2 pointC, vec2 finalPoint) {
    vec3 color = vec3(0.0);
    
    color += vec3(1.0, 0.0, 0.0) * Circle(uv, pointA);      // Red for point A
    color += vec3(0.0, 0.0, 1.0) * Circle(uv, pointB);      // Blue for point B
    color += vec3(0.0, 1.0, 0.0) * Circle(uv, pointC);      // Green for point C
    color += vec3(1.0, 1.0, 1.0) * Circle(uv, finalPoint);  // White for curve point
    
    return color;
}

vec3 RenderBezierCurve(vec2 uv, vec2 pointA, vec2 pointB, vec2 pointC) {
    const int NUM_SEGMENTS = 25;
    vec3 color = vec3(0.0);
    
    vec2 previousPoint = pointA;
    
    for (int i = 1; i <= NUM_SEGMENTS; i++) {
        float t = float(i) / float(NUM_SEGMENTS);
        vec2 currentPoint = Bezier(pointA, pointB, pointC, t);
        color = max(color, Line(uv, currentPoint, previousPoint));
        previousPoint = currentPoint;
    }
    
    return color;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = GetNormalizedUV(fragCoord);
    
    float animationParam = GetAnimationParameter();
    
    vec2 pointA, pointB, pointC;
    GetBezierControlPoints(pointA, pointB, pointC);
    
    vec2 intermediateAC, intermediateCB, finalPoint;
    GetConstructionPoints(pointA, pointB, pointC, animationParam, 
                         intermediateAC, intermediateCB, finalPoint);
    
    vec3 col = vec3(0.0);
    col += RenderControlPoints(uv, pointA, pointB, pointC, finalPoint);
    col += RenderBezierCurve(uv, pointA, pointB, pointC);
    
    fragColor = vec4(col, 1.0);
}
