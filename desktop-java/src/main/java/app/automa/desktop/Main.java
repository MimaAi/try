package app.automa.desktop;

import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.web.WebEngine;
import javafx.scene.web.WebView;
import javafx.stage.Stage;

import netscape.javascript.JSObject;

public class Main extends Application {

    @Override
    public void start(Stage stage) {
        WebView webView = new WebView();
        WebEngine webEngine = webView.getEngine();

        // Load the packaged web UI (place files under resources/static)
        String url = getClass().getResource("/static/index.html").toExternalForm();
        webEngine.load(url);

        // Simple JS bridge example: expose a Java object to JS as "javaBridge"
        JSObject window = (JSObject) webEngine.executeScript("window");
        window.setMember("javaBridge", new JavaBridge());

        Scene scene = new Scene(webView, 1100, 800);
        stage.setTitle("Automa - Desktop");
        stage.setScene(scene);
        stage.show();
    }

    public static void main(String[] args) {
        launch();
    }

    public static class JavaBridge {
        public void log(String s) {
            System.out.println("[JS] " + s);
        }
        // Add more methods to be called from JS
    }
}
