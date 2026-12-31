// Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
(function () {
  function init() {
    var el = document.getElementById('castle-map-viewer');
    var img = el && el.querySelector('img');
    // The plain image is left in place if the viewer can't be used.
    if (!img || typeof OpenSeadragon === 'undefined') {
      return;
    }
    var url = img.src;
    el.removeChild(img);
    var viewer = OpenSeadragon({
      id: 'castle-map-viewer',
      prefixUrl: '',
      drawer: 'canvas',
      tileSources: { type: 'image', url: url },
      background: '#000000',
      showNavigationControl: false,
      showNavigator: true,
      navigatorPosition: 'BOTTOM_RIGHT',
      navigatorAutoFade: false,
      navigatorSizeRatio: 0.18,
      visibilityRatio: 0.8,
      constrainDuringPan: true,
      homeFillsViewer: false,
      minZoomImageRatio: 0.4,
      maxZoomPixelRatio: 2,
      immediateRender: true,
      animationTime: 0.3,
      imageSmoothingEnabled: false,
      gestureSettingsMouse: {
        clickToZoom: false,
        dblClickToZoom: true,
        flickEnabled: true
      }
    });
    viewer.addHandler('open', function () {
      var viewport = viewer.viewport;
      // Start in the middle, where the map's width counts as 1.
      var image = viewer.world.getItemAt(0).getContentSize();
      viewport.panTo(
        new OpenSeadragon.Point(0.5, image.y / image.x / 2), true);
      viewport.zoomTo(viewport.imageToViewportZoom(1), null, true);
    });
    // Smooth the map when it's shrunk, so that the text can be read, but keep
    // the pixels sharp when it isn't.
    var smooth = false;
    viewer.addHandler('update-viewport', function () {
      var image = viewer.world.getItemAt(0);
      if (!image) {
        return;
      }
      var zoom = image.viewportToImageZoom(viewer.viewport.getZoom(true));
      var shrunk = zoom * OpenSeadragon.pixelDensityRatio < 1;
      if (shrunk !== smooth) {
        smooth = shrunk;
        viewer.drawer.setImageSmoothingEnabled(smooth);
      }
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
