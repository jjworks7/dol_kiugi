import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../core/constants/game_balance.dart';
import '../core/theme/app_colors.dart';
import '../models/gem_type.dart';
import '../models/rock_shape.dart';
import '../models/rock_state.dart';

/// Flame 게임 — 돌 집어 들기·드래그·놓기
class RockRoomGame extends FlameGame {
  RockRoomGame();

  late final _RoomBackground _room;
  late final _RockSprite _rock;
  bool _rockPlaced = false;

  @override
  Color backgroundColor() => AppColors.scarletWhite;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _room = _RoomBackground();
    _rock = _RockSprite();

    await add(_room);
    await add(_rock);

    _layoutRoom();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      _layoutRoom();
    }
  }

  void syncRockState(
    RockState state, {
    GemType? appliedGem,
    RockShape shape = RockShape.squished1,
  }) {
    if (!isLoaded) return;
    _rock.expression = _RockExpression.fromRockState(state);
    _rock.bodyColor = appliedGem?.rockColor ?? AppColors.rockBody;
    _rock.shape = shape;
  }

  Rect _floorBounds() {
    final margin = _rock.radius + 8;
    final floorTop = size.y * 0.45 + margin;
    return Rect.fromLTRB(
      margin,
      floorTop,
      size.x - margin,
      size.y - margin,
    );
  }

  void _layoutRoom() {
    final w = size.x;
    final h = size.y;

    _room.size = Vector2(w, h);
    _room.position = Vector2.zero();

    final rockSize = math.min(w, h) * 0.18;
    _rock.radius = rockSize / 2;
    _rock.bounds = _floorBounds();

    if (!_rockPlaced) {
      _rock.position = Vector2(w * 0.5, h * 0.62);
      _rockPlaced = true;
    } else if (!_rock.isHeld) {
      _rock.position = _rock.clampPosition(_rock.position);
    }
  }
}

enum _RockExpression {
  happy,
  normal,
  grumpy,
  dead;

  static _RockExpression fromRockState(RockState state) {
    if (!state.isAlive) return dead;
    if (state.isPeakCondition) return happy;
    if (state.isGrumpy) return grumpy;
    return normal;
  }
}

class _RoomBackground extends PositionComponent {
  _RoomBackground() : super(anchor: Anchor.topLeft);

  @override
  void render(Canvas canvas) {
    final wallHeight = size.y * 0.45;
    final floorTop = wallHeight;

    final wallPaint = Paint()..color = AppColors.roomWall;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, floorTop), wallPaint);

    final floorPaint = Paint()..color = AppColors.roomFloor;
    canvas.drawRect(
      Rect.fromLTWH(0, floorTop, size.x, size.y - floorTop),
      floorPaint,
    );

    final boardPaint = Paint()
      ..color = AppColors.scarletLight.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(
      Rect.fromLTWH(12, 12, size.x - 24, size.y - 24),
      boardPaint,
    );

    final baseboardPaint = Paint()..color = AppColors.scarletLight;
    canvas.drawRect(
      Rect.fromLTWH(0, floorTop - 4, size.x, 4),
      baseboardPaint,
    );
  }
}

class _RockSprite extends PositionComponent with DragCallbacks {
  _RockSprite() : super(anchor: Anchor.center, priority: 1);

  double radius = 32;
  Rect bounds = Rect.zero;
  _RockExpression expression = _RockExpression.normal;
  Color bodyColor = AppColors.rockBody;
  RockShape shape = RockShape.squished1;

  bool _isHeld = false;
  Vector2 _wanderDirection = Vector2(1, 0);
  double _wanderTimer = 2;

  bool get isHeld => _isHeld;

  Vector2 clampPosition(Vector2 pos) {
    if (bounds == Rect.zero) return pos;
    return Vector2(
      pos.x.clamp(bounds.left, bounds.right),
      pos.y.clamp(bounds.top, bounds.bottom),
    );
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    final (scaleX, scaleY) = shape.renderScale;
    final dx = point.x / scaleX;
    final dy = point.y / scaleY;
    return math.sqrt(dx * dx + dy * dy) <= radius * 1.1;
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _isHeld = true;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!_isHeld) return;
    position = clampPosition(position + event.localDelta);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _isHeld = false;
    position = clampPosition(position);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _isHeld = false;
    position = clampPosition(position);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (bounds == Rect.zero || _isHeld) return;

    _wanderTimer -= dt;
    if (_wanderTimer <= 0) {
      _wanderTimer = 2 + math.Random().nextDouble() * 2;
      final angle = math.Random().nextDouble() * math.pi * 2;
      _wanderDirection = Vector2(math.cos(angle), math.sin(angle));
    }

    final next = position + _wanderDirection * GameBalance.rockWanderSpeed * dt;
    final clamped = clampPosition(next);

    if (clamped.x == bounds.left || clamped.x == bounds.right) {
      _wanderDirection.x *= -1;
    }
    if (clamped.y == bounds.top || clamped.y == bounds.bottom) {
      _wanderDirection.y *= -1;
    }

    position = clamped;
  }

  @override
  void render(Canvas canvas) {
    final liftOffset = _isHeld ? -10.0 : 0.0;
    final scale = _isHeld ? 1.08 : 1.0;

    final (scaleX, scaleY) = shape.renderScale;

    canvas.save();
    canvas.translate(0, liftOffset);
    canvas.scale(scale);
    canvas.scale(scaleX, scaleY);

    final shadowAlpha = _isHeld ? 0.2 : 0.35;
    final shadowPaint = Paint()
      ..color = AppColors.rockShadow.withValues(alpha: shadowAlpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(4 / scaleX, (radius * 0.35 + (_isHeld ? 6 : 0)) / scaleY),
        width: radius * 1.6 / scaleX,
        height: radius * 0.5 / scaleY,
      ),
      shadowPaint,
    );

    final color = switch (expression) {
      _RockExpression.dead => AppColors.rockShadow,
      _RockExpression.grumpy => Color.lerp(bodyColor, const Color(0xFF616161), 0.45)!,
      _ => bodyColor,
    };
    final bodyPaint = Paint()..color = color;
    canvas.drawCircle(Offset.zero, radius, bodyPaint);

    if (_isHeld) {
      final ringPaint = Paint()
        ..color = AppColors.scarlet.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 / math.min(scaleX, scaleY);
      canvas.drawCircle(Offset.zero, radius + 4 / math.min(scaleX, scaleY), ringPaint);
    }

    if (expression != _RockExpression.dead) {
      final highlightPaint = Paint()..color = Colors.white.withValues(alpha: 0.25);
      canvas.drawCircle(
        Offset(-radius * 0.25, -radius * 0.25),
        radius * 0.22,
        highlightPaint,
      );
    }

    _drawFace(canvas);
    canvas.restore();
  }

  void _drawFace(Canvas canvas) {
    final eyePaint = Paint()..color = AppColors.textPrimary;
    final mouthPaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    switch (expression) {
      case _RockExpression.dead:
        final xPaint = Paint()
          ..color = AppColors.moodLow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        _drawXEye(canvas, Offset(-radius * 0.28, -radius * 0.05), radius * 0.12, xPaint);
        _drawXEye(canvas, Offset(radius * 0.28, -radius * 0.05), radius * 0.12, xPaint);
      case _RockExpression.grumpy:
        canvas.drawCircle(Offset(-radius * 0.28, -radius * 0.02), radius * 0.08, eyePaint);
        canvas.drawCircle(Offset(radius * 0.28, -radius * 0.02), radius * 0.08, eyePaint);
        canvas.drawLine(
          Offset(-radius * 0.2, radius * 0.22),
          Offset(radius * 0.2, radius * 0.18),
          mouthPaint,
        );
      case _RockExpression.happy:
        canvas.drawCircle(Offset(-radius * 0.28, -radius * 0.08), radius * 0.1, eyePaint);
        canvas.drawCircle(Offset(radius * 0.28, -radius * 0.08), radius * 0.1, eyePaint);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(0, radius * 0.12),
            width: radius * 0.45,
            height: radius * 0.3,
          ),
          0.1,
          math.pi - 0.2,
          false,
          mouthPaint,
        );
      case _RockExpression.normal:
        canvas.drawCircle(Offset(-radius * 0.28, -radius * 0.05), radius * 0.1, eyePaint);
        canvas.drawCircle(Offset(radius * 0.28, -radius * 0.05), radius * 0.1, eyePaint);
        canvas.drawLine(
          Offset(-radius * 0.12, radius * 0.2),
          Offset(radius * 0.12, radius * 0.2),
          mouthPaint,
        );
    }
  }

  void _drawXEye(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawLine(
      Offset(center.dx - size, center.dy - size),
      Offset(center.dx + size, center.dy + size),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + size, center.dy - size),
      Offset(center.dx - size, center.dy + size),
      paint,
    );
  }
}
