package pk.futurewala.myhissab;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import java.util.TimeZone;

public class MainActivity extends FlutterActivity {
    @Override public void configureFlutterEngine(FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        // The time-zone ID comes from Android without network or location access.
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "hissab/device")
            .setMethodCallHandler((call, result) -> {
                if ("timezone".equals(call.method)) result.success(TimeZone.getDefault().getID());
                else result.notImplemented();
            });
    }
}