import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/data/services/mock_market_feed.dart';

void main() {
  group('MockMarketFeed', () {
    late MockMarketFeed feed;

    setUp(() {
      feed = MockMarketFeed()..initialize();
    });

    tearDown(() async {
      await feed.dispose();
    });

    test('initializes all 10 required stocks', () {
      expect(feed.stocks, hasLength(10));
      expect(feed.getStock('RELIANCE'), isNotNull);
      expect(feed.getStock('AXISBANK'), isNotNull);
    });

    test('supports a 50 ticks-per-second mock feed', () async {
      final receivedFrames = <List<Object>>[];
      final subscription = feed.ticks.listen(
        (frame) => receivedFrames.add(frame.cast<Object>()),
      );

      feed.start(ticksPerSecond: 50);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      feed.stop();
      await subscription.cancel();

      // Each frame contains one update for every stock. Batching means the
      // Cubit only needs one state emission per timer interval.
      expect(receivedFrames, isNotEmpty);
      expect(receivedFrames.first, hasLength(10));
    });
  });
}
