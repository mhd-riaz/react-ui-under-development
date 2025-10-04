import {
  Navigate,
  Route,
  BrowserRouter as Router,
  Routes,
} from "react-router-dom";
import "./App.css";

function HomePage() {
  return (
    <div className="container">
      <div className="icon">⚡</div>

      <h1>Developer at Work</h1>
      <div className="subtitle">Building Something Amazing</div>

      <div className="main-message">
        <strong>This site is NOT for sale</strong>
        <br />
        Don't bother calling me - I'm a developer myself, currently building my
        own application.
      </div>

      <div className="warning-box">
        <div className="warning-title">
          <span>⚠️</span>
          <span>Notice to Domain Brokers & Buyers</span>
        </div>
        <div className="warning-text">
          This domain is actively being developed by its owner. No offers will
          be considered. Please respect the developer's time and refrain from
          unsolicited contact.
        </div>
      </div>

      <div className="features">
        <div className="feature">
          <div className="feature-icon">💻</div>
          <div className="feature-text">Full-Stack Developer</div>
        </div>
        <div className="feature">
          <div className="feature-icon">🚀</div>
          <div className="feature-text">In Development</div>
        </div>
        <div className="feature">
          <div className="feature-icon">🛠️</div>
          <div className="feature-text">Custom Built</div>
        </div>
      </div>

      <div className="footer">
        <div className="pulse">🔨 Portfolio coming soon...</div>
        <br />
        <small>© {new Date().getFullYear()} - Developer's Workspace</small>
      </div>
    </div>
  );
}

function App() {
  return (
    <Router>
      <Routes>
        {/* Main route for the home page */}
        <Route path="/" element={<HomePage />} />

        {/* Wildcard route - redirects any other path to home */}
        <Route path="/*" element={<Navigate to="/" replace />} />
      </Routes>
    </Router>
  );
}

export default App;
