require('react-native-gesture-handler/jestSetup');

// jestSetup stubs the native module but leaves GestureHandlerRootView pointing at
// a native component the renderer cannot instantiate — a plain View will do.
jest.mock('react-native-gesture-handler', () => {
  const actual = jest.requireActual('react-native-gesture-handler');
  const { View } = require('react-native');
  return { ...actual, GestureHandlerRootView: View };
});

jest.mock('react-native-reanimated', () => {
  const Reanimated = require('react-native-reanimated/mock');
  Reanimated.default.call = () => {};
  return Reanimated;
});

jest.mock('react-native-config', () => ({
  API_URL: 'http://localhost:3001',
}));

jest.mock('@react-native-async-storage/async-storage', () =>
  require('@react-native-async-storage/async-storage/jest/async-storage-mock'),
);

jest.mock('react-native-maps', () => {
  const React = require('react');
  const { View } = require('react-native');
  class MockMapView extends React.Component {
    render() {
      return React.createElement('MapView', this.props, this.props.children);
    }
  }
  class MockMarker extends React.Component {
    render() {
      return React.createElement('Marker', this.props, this.props.children);
    }
  }
  return {
    __esModule: true,
    default: MockMapView,
    Marker: MockMarker,
  };
});

jest.mock('react-native-map-clustering', () => {
  const React = require('react');
  const { View } = require('react-native');
  return props => React.createElement('ClusteredMapView', props, props.children);
});

// The MapLibre bindings reach for their native module on import, which does not
// exist under jest — swap the components for host components and stub the
// imperative bits the app uses.
jest.mock('@maplibre/maplibre-react-native', () => {
  const React = require('react');
  const component = name => props =>
    React.createElement(name, props, props.children);

  return {
    __esModule: true,
    MapView: React.forwardRef((props, _ref) =>
      React.createElement('MapView', props, props.children),
    ),
    Camera: React.forwardRef((props, _ref) =>
      React.createElement('Camera', props, props.children),
    ),
    ShapeSource: component('ShapeSource'),
    CircleLayer: component('CircleLayer'),
    SymbolLayer: component('SymbolLayer'),
    UserLocation: component('UserLocation'),
    LocationManager: {
      start: jest.fn(),
      stop: jest.fn(),
      getLastKnownLocation: jest.fn(() => Promise.resolve(null)),
      addListener: jest.fn(),
      removeListener: jest.fn(),
    },
    requestAndroidLocationPermissions: jest.fn(() => Promise.resolve(true)),
  };
});

// The shipped mock is a default export, hence the `.default`.
jest.mock('react-native-safe-area-context', () =>
  require('react-native-safe-area-context/jest/mock').default,
);

jest.mock('react-native-webview', () => {
  const React = require('react');
  const WebView = props => React.createElement('WebView', props, props.children);
  return { __esModule: true, default: WebView, WebView };
});

jest.mock('react-native-vector-icons/Ionicons', () => 'Icon');
