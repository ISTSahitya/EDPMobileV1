import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewIframeExample extends StatefulWidget {
  const WebViewIframeExample({super.key});

  @override
  State<WebViewIframeExample> createState() => _WebViewIframeExampleState();
}

class _WebViewIframeExampleState extends State<WebViewIframeExample> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // Initialize the WebViewController
    final PlatformWebViewControllerCreationParams params =
        const PlatformWebViewControllerCreationParams();

    final WebViewController controller =
        WebViewController.fromPlatformCreationParams(params);

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            debugPrint('WebView is loading (progress : $progress%)');
          },
          onPageStarted: (String url) {
            debugPrint('Page started loading: $url');
          },
          onPageFinished: (String url) {
            debugPrint('Page finished loading: $url');
          },
        ),
      )
      ..loadHtmlString(_iframeHtmlContent());

    _controller = controller;
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    bool isTablet = size.width >= 768 && size.width < 1024;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 20),
      child: SizedBox(
        height: isTablet ? 500 : 300,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: WebViewWidget(controller: _controller),
        ),
      ),
    );
  }

  String _iframeHtmlContent() {
    return '''
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="initial-scale=1,maximum-scale=1,user-scalable=no" />
    <title>Intro to MapView - Create a 2D map | Sample | ArcGIS Maps SDK for JavaScript 4.31</title>
    <style>
      html,
      body,
      #viewDiv {
        padding: 0;
        margin: 0;
        height: 100%;
        width: 100%;
      }
    </style>

    <link rel="stylesheet" href="https://js.arcgis.com/4.31/esri/themes/light/main.css" />
    <script src="https://js.arcgis.com/4.31/"></script>

    <!--script>
      require(["esri/Map", "esri/views/MapView"], (Map, MapView) => {
        const map = new Map({
          basemap: "hybrid"
        });

        const view = new MapView({
          container: "viewDiv",
          map: map,
          zoom: 5,
          center: [54.38801930824029,24.463447854622405] // longitude, latitude
        });
      });
    </script-->
	
	    
	
	    <script>
        require([
            "esri/Map",
            "esri/views/MapView",
            "esri/Graphic",
            "esri/layers/GraphicsLayer"
        ], function(Map, MapView, Graphic, GraphicsLayer) {

            // Create the map
            var map = new Map({
                basemap: "streets"
            });

            // Create the map view
            var view = new MapView({
                container: "viewDiv",
                map: map,
                center: [54.38801930824029,24.463447854622405], // Longitude, latitude (Los Angeles)
                zoom: 10
            });

            // Create a graphics layer
            var graphicsLayer = new GraphicsLayer();
            map.add(graphicsLayer);

            // Create a point
          // Create a point
            var point = {
                type: "point",
                longitude: 54.38801930824029,
                latitude: 24.463447854622405
            };

            // Define marker symbol
            var markerSymbol = {
                type: "simple-marker",
                color: "red",
                outline: {
                    color: "white",
                    width: 1
                }
            };
			
			let symbol = {
			  type: "picture-marker",  // autocasts as new PictureMarkerSymbol()
			  url: "https://res.cloudinary.com/dgfnkjluv/image/upload/v1741759152/2x_uoqktg.png",
			  width: "70px",
			  height: "64px"
			};

            // Define popup template
            var popupTemplate = {
                title: "Environmental Agency, Abu Dhabi",
            };

            // Create a graphic (marker with popup)
            var pointGraphic = new Graphic({
                geometry: point,
                symbol: symbol,
                popupTemplate: popupTemplate
            });

            // Add the graphic (marker) to the map
            graphicsLayer.add(pointGraphic);

            // Wait until the view is ready, then open the popup
            view.when(function() {
                view.popup.defaultPopupTemplateEnabled = true; // Ensure popups are enabled
                view.popup.open({
                  
                title: "Environmental Agency, Abu Dhabi",
                    location: point
                });
            });

        });
    </script>
  </head>

  <body>
    <div id="viewDiv"></div>
  </body>
</html>

''';
  }
}
