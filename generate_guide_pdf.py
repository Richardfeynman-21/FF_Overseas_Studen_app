import subprocess
import os
import sys

# HTML template with rich CSS styling for publication-grade PDF
html_content = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Fly & Flourish Overseas Student App - Architecture & Engineering Guide</title>
<style>
  @page {
    size: A4;
    margin: 18mm 14mm 18mm 14mm;
    @bottom-right {
      content: counter(page);
      font-size: 8pt;
      color: #64748b;
      font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    }
    @bottom-left {
      content: "Fly & Flourish Overseas • Flutter Architecture & Engineering Guide";
      font-size: 8pt;
      color: #64748b;
      font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    }
  }

  *, *:before, *:after {
    box-sizing: border-box;
  }

  body {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
    color: #1e293b;
    background: #ffffff;
    line-height: 1.55;
    font-size: 9.5pt;
    margin: 0;
    padding: 0;
  }

  /* Cover Page */
  .cover {
    page-break-after: always;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    height: 98vh;
    padding: 40px 30px;
    background: linear-gradient(135deg, #0f172a 0%, #1e3a8a 50%, #1e40af 100%);
    color: #ffffff;
    border-radius: 12px;
  }

  .cover-header {
    margin-top: 40px;
  }

  .cover-badge {
    display: inline-block;
    background: rgba(245, 158, 11, 0.2);
    color: #fbbf24;
    border: 1px solid rgba(245, 158, 11, 0.4);
    padding: 6px 14px;
    border-radius: 20px;
    font-size: 9pt;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 1px;
    margin-bottom: 24px;
  }

  .cover-title {
    font-size: 28pt;
    font-weight: 800;
    line-height: 1.2;
    margin: 0 0 12px 0;
    letter-spacing: -0.5px;
    color: #ffffff;
  }

  .cover-subtitle {
    font-size: 13pt;
    font-weight: 400;
    color: #cbd5e1;
    margin: 0 0 28px 0;
    max-width: 600px;
    line-height: 1.4;
  }

  .cover-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 16px;
    background: rgba(255, 255, 255, 0.07);
    padding: 20px;
    border-radius: 10px;
    border: 1px solid rgba(255, 255, 255, 0.12);
    margin-top: 30px;
  }

  .cover-item {
    font-size: 9pt;
  }

  .cover-item-label {
    color: #94a3b8;
    text-transform: uppercase;
    font-size: 7.5pt;
    letter-spacing: 0.5px;
    margin-bottom: 3px;
  }

  .cover-item-val {
    font-weight: 600;
    color: #ffffff;
  }

  .cover-footer {
    border-top: 1px solid rgba(255, 255, 255, 0.15);
    padding-top: 18px;
    font-size: 8.5pt;
    color: #94a3b8;
    display: flex;
    justify-content: space-between;
  }

  /* Typography */
  h1 {
    font-size: 18pt;
    font-weight: 800;
    color: #0f172a;
    border-bottom: 2.5px solid #1e40af;
    padding-bottom: 6px;
    margin-top: 28px;
    margin-bottom: 14px;
    letter-spacing: -0.3px;
    page-break-after: avoid;
  }

  h2 {
    font-size: 13pt;
    font-weight: 700;
    color: #1e3a8a;
    margin-top: 20px;
    margin-bottom: 8px;
    border-left: 4px solid #f59e0b;
    padding-left: 10px;
    page-break-after: avoid;
  }

  h3 {
    font-size: 10.5pt;
    font-weight: 700;
    color: #334155;
    margin-top: 14px;
    margin-bottom: 6px;
    page-break-after: avoid;
  }

  p {
    margin: 0 0 10px 0;
    text-align: justify;
  }

  ul, ol {
    margin: 0 0 12px 0;
    padding-left: 20px;
  }

  li {
    margin-bottom: 4px;
  }

  /* Tables */
  table {
    width: 100%;
    border-collapse: collapse;
    margin: 12px 0 16px 0;
    font-size: 8.5pt;
    page-break-inside: avoid;
  }

  th {
    background: #1e3a8a;
    color: #ffffff;
    font-weight: 600;
    text-align: left;
    padding: 7px 10px;
    border: 1px solid #1e3a8a;
  }

  td {
    padding: 6px 10px;
    border: 1px solid #e2e8f0;
    vertical-align: top;
  }

  tr:nth-child(even) td {
    background: #f8fafc;
  }

  /* Code & Pre */
  code {
    font-family: 'JetBrains Mono', 'Fira Code', 'Courier New', Courier, monospace;
    font-size: 8pt;
    background: #f1f5f9;
    color: #0f172a;
    padding: 1.5px 4px;
    border-radius: 4px;
    border: 1px solid #e2e8f0;
  }

  pre {
    background: #0f172a;
    color: #e2e8f0;
    padding: 12px 14px;
    border-radius: 8px;
    font-size: 7.5pt;
    line-height: 1.45;
    overflow-x: auto;
    margin: 10px 0 14px 0;
    page-break-inside: avoid;
    font-family: 'JetBrains Mono', 'Fira Code', monospace;
    border: 1px solid #334155;
  }

  pre code {
    background: transparent;
    color: inherit;
    padding: 0;
    border: none;
    font-size: inherit;
  }

  /* Callout Boxes */
  .callout {
    border-radius: 8px;
    padding: 10px 14px;
    margin: 12px 0;
    page-break-inside: avoid;
    font-size: 8.5pt;
    display: flex;
    gap: 10px;
    align-items: flex-start;
  }

  .callout-info {
    background: #eff6ff;
    border-left: 4px solid #3b82f6;
    color: #1e40af;
  }

  .callout-warning {
    background: #fffbeb;
    border-left: 4px solid #f59e0b;
    color: #92400e;
  }

  .callout-danger {
    background: #fef2f2;
    border-left: 4px solid #ef4444;
    color: #991b1b;
  }

  .callout-success {
    background: #f0fdf4;
    border-left: 4px solid #22c55e;
    color: #166534;
  }

  .callout-icon {
    font-weight: 800;
    font-size: 11pt;
  }

  /* Cards & Grid */
  .grid-2 {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 12px;
    margin: 12px 0;
    page-break-inside: avoid;
  }

  .card {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 8px;
    padding: 10px 12px;
    page-break-inside: avoid;
  }

  .card-title {
    font-weight: 700;
    color: #1e3a8a;
    font-size: 9pt;
    margin-bottom: 4px;
  }

  /* Badges */
  .badge {
    display: inline-block;
    padding: 2px 6px;
    border-radius: 4px;
    font-size: 7pt;
    font-weight: 600;
    text-transform: uppercase;
  }

  .badge-core { background: #dbeafe; color: #1e40af; }
  .badge-auth { background: #dcfce7; color: #166534; }
  .badge-ui { background: #fef3c7; color: #92400e; }
  .badge-native { background: #f3e8ff; color: #6b21a8; }
  .badge-tool { background: #e2e8f0; color: #334155; }

  /* Tree Diagram */
  .tree {
    font-family: monospace;
    font-size: 7.8pt;
    line-height: 1.4;
    background: #f8fafc;
    padding: 10px;
    border-radius: 6px;
    border: 1px solid #cbd5e1;
    margin: 10px 0;
  }

  .page-break {
    page-break-before: always;
  }

  /* Diagram SVG styling */
  .diagram-container {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 8px;
    padding: 12px;
    margin: 12px 0;
    text-align: center;
    page-break-inside: avoid;
  }
</style>
</head>
<body>

<!-- ================= COVER PAGE ================= -->
<div class="cover">
  <div class="cover-header">
    <div class="cover-badge">Complete Architectural & Engineering Blueprint</div>
    <div class="cover-title">Fly & Flourish Overseas<br>Student Portal Mobile App</div>
    <div class="cover-subtitle">
      A comprehensive deep dive into workspace structure, file taxonomy, native platform bridging, 
      Clean Architecture with Riverpod & GoRouter, and end-to-end Flutter development workflows.
    </div>

    <div class="cover-grid">
      <div class="cover-item">
        <div class="cover-item-label">Target Workspace</div>
        <div class="cover-item-val">/media/rishi/Ubuntu/Reddy/FF_Overseas_Client_app</div>
      </div>
      <div class="cover-item">
        <div class="cover-item-label">Package / Project Name</div>
        <div class="cover-item-val">ff_overseas_student (v1.0.0+1)</div>
      </div>
      <div class="cover-item">
        <div class="cover-item-label">Flutter SDK Target</div>
        <div class="cover-item-val">&gt;= 3.24.0 (Dart ^3.5.0)</div>
      </div>
      <div class="cover-item">
        <div class="cover-item-label">Architecture Pattern</div>
        <div class="cover-item-val">Feature-First Clean Architecture + Riverpod</div>
      </div>
      <div class="cover-item">
        <div class="cover-item-label">Backend Ecosystem</div>
        <div class="cover-item-val">Dual Microservices: Rust/Axum + Python/FastAPI</div>
      </div>
      <div class="cover-item">
        <div class="cover-item-label">Prepared By</div>
        <div class="cover-item-val">Google Antigravity AI &amp; Parallel Sub-Agent Swarm</div>
      </div>
    </div>
  </div>

  <div class="cover-footer">
    <span>Production Architecture Specification • Confidential</span>
    <span>October 2026</span>
  </div>
</div>

<!-- ================= EXECUTIVE SUMMARY ================= -->
<h1>1. Executive Summary &amp; Project Overview</h1>

<p>
The <strong>Fly &amp; Flourish Overseas Student Portal</strong> (<code>ff_overseas_student</code>) is an enterprise-grade cross-platform mobile client built with Flutter. It is designed to assist international students navigating university discovery, applications, document verification, visa tracking, counselor messaging, and AI education advisory across major destination countries including the United States, United Kingdom, Canada, Australia, Germany, and Ireland.
</p>

<p>
Unlike conventional web frontends that proxy requests through a Next.js BFF (Backend-for-Frontend) layer, this mobile application is architected to interface <strong>directly with dual high-performance backends</strong> via the <strong>Orbit API Gateway</strong>:
</p>

<div class="diagram-container">
  <svg viewBox="0 0 680 180" style="width: 100%; max-width: 650px; height: auto;">
    <!-- Mobile App Node -->
    <rect x="20" y="55" width="180" height="70" rx="8" fill="#1e3a8a" stroke="#1e40af" stroke-width="2"/>
    <text x="110" y="85" fill="#ffffff" font-size="11" font-weight="bold" text-anchor="middle" font-family="sans-serif">Flutter Mobile App</text>
    <text x="110" y="105" fill="#cbd5e1" font-size="9" text-anchor="middle" font-family="sans-serif">ff_overseas_student</text>

    <!-- Arrows -->
    <line x1="200" y1="75" x2="290" y2="45" stroke="#f59e0b" stroke-width="2" marker-end="url(#arrowhead)"/>
    <line x1="200" y1="105" x2="290" y2="135" stroke="#3b82f6" stroke-width="2" marker-end="url(#arrowhead)"/>

    <!-- Gateway / Dispatch Box -->
    <rect x="290" y="10" width="160" height="60" rx="6" fill="#eff6ff" stroke="#3b82f6" stroke-width="1.5"/>
    <text x="370" y="32" fill="#1e3a8a" font-size="10" font-weight="bold" text-anchor="middle" font-family="sans-serif">Rust / Axum Core</text>
    <text x="370" y="47" fill="#64748b" font-size="8" text-anchor="middle" font-family="sans-serif">Port 8080 (10.0.2.2:8080)</text>
    <text x="370" y="60" fill="#475569" font-size="7.5" text-anchor="middle" font-family="sans-serif">Auth • Applications • Vault • WSS Chat</text>

    <rect x="290" y="110" width="160" height="60" rx="6" fill="#fffbeb" stroke="#f59e0b" stroke-width="1.5"/>
    <text x="370" y="132" fill="#92400e" font-size="10" font-weight="bold" text-anchor="middle" font-family="sans-serif">Python / FastAPI</text>
    <text x="370" y="147" fill="#64748b" font-size="8" text-anchor="middle" font-family="sans-serif">Port 8000 (10.0.2.2:8000)</text>
    <text x="370" y="160" fill="#475569" font-size="7.5" text-anchor="middle" font-family="sans-serif">Catalogs • Filtering • AI Advisor</text>

    <!-- Cloud / Database -->
    <rect x="500" y="60" width="160" height="60" rx="6" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
    <text x="580" y="85" fill="#ffffff" font-size="10" font-weight="bold" text-anchor="middle" font-family="sans-serif">Data Persistence</text>
    <text x="580" y="102" fill="#94a3b8" font-size="8" text-anchor="middle" font-family="sans-serif">PostgreSQL 16 + Redis + S3</text>

    <line x1="450" y1="40" x2="500" y2="75" stroke="#94a3b8" stroke-width="1.5"/>
    <line x1="450" y1="140" x2="500" y2="105" stroke="#94a3b8" stroke-width="1.5"/>

    <defs>
      <marker id="arrowhead" markerWidth="7" markerHeight="5" refX="6" refY="2.5" orient="auto">
        <polygon points="0 0, 7 2.5, 0 5" fill="#1e3a8a"/>
      </marker>
    </defs>
  </svg>
</div>

<div class="grid-2">
  <div class="card">
    <div class="card-title">1. Rust / Axum Core Microservice (Port 8080)</div>
    <p style="font-size: 8.5pt; margin: 0;">
      High-throughput async backend handling mission-critical business transactions: JWT authentication, student profile, university application pipeline, document vault multipart uploads, and bidirectional WebSocket counselor chat with 30-second heartbeats.
    </p>
  </div>
  <div class="card">
    <div class="card-title">2. Python / FastAPI Catalog &amp; AI Service (Port 8000)</div>
    <p style="font-size: 8.5pt; margin: 0;">
      Data-rich service driving university directory queries, degree level filtering, QS ranking sort, tuition calculations, and LLM-powered AI education advisor chat streams for SOP reviews and eligibility evaluations.
    </p>
  </div>
</div>

<div class="callout callout-info">
  <div class="callout-icon">ℹ</div>
  <div>
    <strong>Android Emulator Localhost Loopback (<code>10.0.2.2</code>):</strong> Android Virtual Devices run in an isolated QEMU network segment. To access services running on host machine ports <code>8080</code> and <code>8000</code>, the app dynamically routes to <code>http://10.0.2.2:8080</code> and <code>http://10.0.2.2:8000</code> in debug mode, and resolves to <code>api.ffoverseas.in</code> and <code>catalog.ffoverseas.in</code> in release mode.
  </div>
</div>

<!-- ================= WORKSPACE TOPOLOGY ================= -->
<div class="page-break"></div>
<h1>2. Workspace Topology &amp; Directory Architecture</h1>

<p>
The workspace follows standard Flutter project layout conventions augmented with <strong>Feature-First Clean Architecture</strong>. Below is the structural hierarchy of top-level directories and configuration files:
</p>

<div class="tree">
FF_Overseas_Client_app/
├── <b>lib/</b>                              <span style="color:#2563eb;"># Core Dart application source code</span>
│   ├── app.dart                      <span style="color:#64748b;"># Root MaterialApp widget &amp; theme configuration</span>
│   ├── main.dart                     <span style="color:#64748b;"># Entrypoint main(), ProviderScope &amp; SystemChrome setup</span>
│   ├── <b>core/</b>                         <span style="color:#64748b;"># App-wide infrastructure (network, storage, router, theme)</span>
│   ├── <b>features/</b>                     <span style="color:#64748b;"># Domain feature modules (auth, apps, chat, profile, etc.)</span>
│   └── <b>shared/</b>                       <span style="color:#64748b;"># Reusable presentational widgets &amp; UI building blocks</span>
├── <b>android/</b>                          <span style="color:#16a34a;"># Native Android runner (Kotlin DSL Gradle build system)</span>
├── <b>ios/</b>                              <span style="color:#9333ea;"># Native iOS runner (Xcode project, CocoaPods, Swift)</span>
├── <b>web/</b>                              <span style="color:#0891b2;"># Progressive Web App runner &amp; bootstrap HTML</span>
├── <b>linux/</b>, <b>macos/</b>, <b>windows/</b>         <span style="color:#475569;"># Desktop native runners (GTK+ C++, Cocoa, Win32)</span>
├── <b>test/</b>                             <span style="color:#d97706;"># Automated test suite (unit, widget, integration tests)</span>
├── <b>.dart_tool/</b>                       <span style="color:#dc2626;"># [Generated] Dart &amp; Flutter build cache and package configs</span>
├── <b>build/</b>                            <span style="color:#dc2626;"># [Generated] Intermediate compiler objects and final APKs/AABs</span>
├── <b>pubspec.yaml</b>                      <span style="color:#b45309;"># Project manifest, dependencies, assets &amp; SDK constraints</span>
├── <b>pubspec.lock</b>                      <span style="color:#b45309;"># Cryptographic snapshot of exact transitive dependency versions</span>
├── <b>analysis_options.yaml</b>             <span style="color:#475569;"># Static code analyzer and linter ruleset</span>
├── <b>FLUTTER_APP_PLAN.md</b>               <span style="color:#475569;"># Detailed multi-phase architectural roadmap</span>
├── <b>.metadata</b>                         <span style="color:#475569;"># Flutter tool tracking &amp; platform migration configuration</span>
├── <b>.flutter-plugins-dependencies</b>     <span style="color:#475569;"># [Generated] Machine-specific native plugin resolution index</span>
└── <b>.gitignore</b>                        <span style="color:#475569;"># Version control exclusion rules</span>
</div>

<h2>Directory Purpose &amp; Lifecycle Matrix</h2>

<table>
  <thead>
    <tr>
      <th style="width: 18%;">Directory</th>
      <th style="width: 14%;">Type / Stack</th>
      <th style="width: 48%;">Purpose &amp; What It Represents</th>
      <th style="width: 20%;">How Formed</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>lib/</code></td>
      <td><span class="badge badge-core">Dart / Flutter</span></td>
      <td>
        The complete Dart codebase containing business logic, screens, Riverpod state notifiers, data sources, and themes. This is where 95% of developer effort resides.
      </td>
      <td><code>flutter create</code> &amp; Developer code</td>
    </tr>
    <tr>
      <td><code>android/</code></td>
      <td><span class="badge badge-native">Kotlin / Gradle</span></td>
      <td>
        The complete native Android project. Compiles into the Android APK/AAB package, hosts the <code>FlutterActivity</code>, manages native OS permissions, app signing keystores, and Gradle dependencies.
      </td>
      <td><code>flutter create</code> template</td>
    </tr>
    <tr>
      <td><code>ios/</code></td>
      <td><span class="badge badge-native">Swift / Xcode</span></td>
      <td>
        The complete native iOS Xcode project. Hosts the <code>FlutterViewController</code>, CocoaPods dependencies, <code>Info.plist</code> OS permissions, and Apple App Store signing credentials.
      </td>
      <td><code>flutter create</code> template</td>
    </tr>
    <tr>
      <td><code>web/</code></td>
      <td><span class="badge badge-tool">HTML / JS / PWA</span></td>
      <td>
        Web runner entry point containing <code>index.html</code>, <code>manifest.json</code>, web workers, and favicon assets for running Flutter in the browser via CanvasKit/HTML/Wasm.
      </td>
      <td><code>flutter create</code> template</td>
    </tr>
    <tr>
      <td><code>linux/ macos/ windows/</code></td>
      <td><span class="badge badge-tool">C++ / Swift / CMake</span></td>
      <td>
        Desktop platform runners. Each folder houses a native host window (GTK on Linux, Cocoa on macOS, Win32 on Windows) that embeds the Flutter Engine.
      </td>
      <td><code>flutter create</code> template</td>
    </tr>
    <tr>
      <td><code>test/</code></td>
      <td><span class="badge badge-core">Dart Test</span></td>
      <td>
        Automated test harness for unit tests (repositories, models, notifiers), widget component tests (screen rendering, interaction), and golden UI comparison tests.
      </td>
      <td><code>flutter create</code> &amp; Developer code</td>
    </tr>
    <tr>
      <td><code>.dart_tool/</code></td>
      <td><span class="badge badge-tool">Generated Cache</span></td>
      <td>
        Internal Dart SDK cache directory. Contains <code>package_config.json</code> (mapping imports to disk paths), incremental compiler caches, and <code>build_runner</code> artifacts.
      </td>
      <td><code>flutter pub get</code> (Auto-created)</td>
    </tr>
    <tr>
      <td><code>build/</code></td>
      <td><span class="badge badge-tool">Compiler Output</span></td>
      <td>
        Destination for all compiled artifacts: kernel snapshots (<code>app.dill</code>), Ahead-Of-Time (AOT) machine code (<code>libapp.so</code>), Android Gradle builds, and generated APKs/AABs.
      </td>
      <td><code>flutter build / run</code> (Auto-created)</td>
    </tr>
  </tbody>
</table>

<!-- ================= CONFIG & METADATA FILES ================= -->
<div class="page-break"></div>
<h1>3. Root Configuration &amp; Tooling Files</h1>

<h3>1. <code>pubspec.yaml</code> — The Application Manifest</h3>
<p>
The single most important configuration file in a Flutter application. Written in YAML, it dictates the package identity, versioning, minimum SDK constraints, third-party libraries, and static asset registrations.
</p>
<pre><code>name: ff_overseas_student
description: "Fly & Flourish Overseas Student Portal Mobile Application"
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1      # State management
  go_router: ^14.8.1             # Declarative routing & auth redirect guards
  dio: ^5.8.0+1                  # HTTP networking client
  web_socket_channel: ^3.0.2     # Real-time WebSocket counselor chat
  flutter_secure_storage: ^9.2.4 # Hardware-backed keystore/keychain storage
  cached_network_image: ^3.4.1   # University logo & image caching
  file_picker: ^8.3.7            # Document vault file selection</code></pre>

<h3>2. <code>pubspec.lock</code> — Cryptographic Dependency Lockfile</h3>
<p>
Generated automatically by <code>flutter pub get</code>. While <code>pubspec.yaml</code> specifies acceptable version ranges (e.g. <code>^2.6.1</code>), <code>pubspec.lock</code> records the exact resolved version and SHA-256 cryptographic hash of every single direct and transitive package (1,403 lines in this workspace). It guarantees 100% reproducible builds across all developer workstations and CI/CD pipelines.
</p>

<h3>3. <code>analysis_options.yaml</code> — Code Quality &amp; Linter Configuration</h3>
<p>
Defines the static analysis rules enforced by the Dart analyzer during compilation and IDE editing. In this workspace, it extends <code>package:flutter_lints/flutter.yaml</code> and enforces:
</p>
<ul>
  <li><code>prefer_const_constructors: true</code> — Drastically reduces garbage collection overhead by reusing immutable widget instances in memory.</li>
  <li><code>prefer_final_fields: true</code> &amp; <code>prefer_const_literals_to_create_immutables: true</code>.</li>
  <li><code>avoid_print: true</code> — Prevents debugging statements from leaking sensitive student data to system logcat in production.</li>
  <li>Excludes auto-generated files and native platform folders from analysis.</li>
</ul>

<div class="callout callout-warning">
  <div class="callout-icon">⚠️</div>
  <div>
    <strong>Workspace Hygiene Note:</strong> The current root <code>.gitignore</code> in the workspace contains exclusions for IntelliJ and Eclipse, but is missing standard Flutter ignore patterns. Files like <code>.dart_tool/</code>, <code>build/</code>, <code>.flutter-plugins*</code>, and <code>android/local.properties</code> must be added to <code>.gitignore</code> to prevent committing machine-specific paths (e.g. <code>/home/rishi/flutter</code>) to version control.
  </div>
</div>

<h3>4. <code>.metadata</code> &amp; <code>.flutter-plugins-dependencies</code></h3>
<ul>
  <li><code>.metadata</code>: Maintained by the Flutter SDK to track the active engine revision (<code>4cf24164...</code>), release channel (<code>stable</code>), and project type. It protects developer-customized files (like <code>main.dart</code> and Xcode project files) from being overwritten during <code>flutter create .</code> migrations.</li>
  <li><code>.flutter-plugins-dependencies</code>: A machine-generated JSON registry that bridges Flutter plugins (e.g. <code>flutter_secure_storage</code>, <code>image_picker</code>) to their physical paths in the local <code>~/.pub-cache</code> directory for native Gradle and Xcode build systems.</li>
</ul>

<!-- ================= NATIVE PLATFORM BRIDGING ================= -->
<div class="page-break"></div>
<h1>4. Native Platform Bridging (Android &amp; iOS Deep Dive)</h1>

<p>
Flutter does not compile Dart code into native Android or iOS UI widgets (buttons, text fields). Instead, it runs an Ahead-of-Time (AOT) compiled C++ rendering engine (Skia or Impeller) that draws pixels directly to a single native surface. Understanding this native wrapper is crucial for configuring permissions, background tasks, and native SDKs.
</p>

<h2>4.1 Android Platform (<code>android/</code>)</h2>
<p>
This project adopts modern <strong>Gradle Kotlin DSL (<code>.gradle.kts</code>)</strong> with Android Gradle Plugin (AGP) <code>9.1.0</code> and Gradle <code>9.3.1</code>.
</p>

<table>
  <thead>
    <tr>
      <th style="width: 25%;">File / Path</th>
      <th style="width: 50%;">Technical Function</th>
      <th style="width: 25%;">Developer Action</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>settings.gradle.kts</code></td>
      <td>
        Bootstraps Gradle repositories (<code>google()</code>, <code>mavenCentral()</code>), imports Flutter Gradle plugin logic from the SDK, and includes the <code>:app</code> module.
      </td>
      <td>Rarely edited; modify only when adding custom Gradle plugins or private Maven repos.</td>
    </tr>
    <tr>
      <td><code>build.gradle.kts</code> (Root)</td>
      <td>
        Root build orchestration. Configures global settings shared by all subprojects and redirects build outputs into the root Flutter <code>build/</code> directory.
      </td>
      <td>Modify for enterprise Maven mirrors or root build tasks.</td>
    </tr>
    <tr>
      <td><code>app/build.gradle.kts</code></td>
      <td>
        The core Android app build specification. Configures application ID (<code>in.ffoverseas.ff_overseas_student</code>), target/compile SDK versions, Java 17 bytecode compatibility (<code>JavaVersion.VERSION_17</code>), and release signing configs.
      </td>
      <td><strong>Crucial:</strong> Add production keystore signing configs, ProGuard rules, and native dependencies here.</td>
    </tr>
    <tr>
      <td><code>gradle-wrapper.properties</code></td>
      <td>
        Pins the exact Gradle binary (<code>gradle-9.3.1-all.zip</code>) used to build the app, guaranteeing deterministic builds on CI/CD.
      </td>
      <td>Upgraded via <code>./gradlew wrapper</code>.</td>
    </tr>
    <tr>
      <td><code>AndroidManifest.xml</code><br>(<code>app/src/main/</code>)</td>
      <td>
        Declares app package, launch activities, OS themes (<code>LaunchTheme</code>, <code>NormalTheme</code>), intent filters for deep linking, hardware acceleration, and runtime permissions.
      </td>
      <td><strong>Action Required:</strong> Add camera, storage, and Internet permissions.</td>
    </tr>
    <tr>
      <td><code>MainActivity.kt</code></td>
      <td>
        Extends <code>FlutterActivity</code>. Creates the native window surface, connects to the Flutter Engine, and acts as the receiver for Platform Channels (<code>MethodChannel</code>).
      </td>
      <td>Edit when writing custom native Kotlin code or handling Android OS callbacks.</td>
    </tr>
  </tbody>
</table>

<div class="callout callout-danger">
  <div class="callout-icon">🚨</div>
  <div>
    <strong>CRITICAL AUDIT FINDING — Missing Internet Permission in Release Mode:</strong><br>
    In this codebase, <code>android.permission.INTERNET</code> is currently only defined in <code>android/app/src/debug/AndroidManifest.xml</code>. When compiling release builds (<code>flutter build apk --release</code>), Gradle uses <code>src/main/AndroidManifest.xml</code>. <strong>Network calls (Dio REST and WebSockets) will immediately fail in release builds</strong> unless the following tag is added to <code>android/app/src/main/AndroidManifest.xml</code>:
    <br><code>&lt;uses-permission android:name="android.permission.INTERNET"/&gt;</code>
  </div>
</div>

<h2>4.2 iOS Platform (<code>ios/</code>)</h2>
<ul>
  <li><code>Podfile</code>: CocoaPods dependency file orchestrating native iOS static and dynamic frameworks required by Flutter plugins.</li>
  <li><code>Runner.xcodeproj</code> &amp; <code>Runner.xcworkspace</code>: Xcode project bundles configuring compilation schemes, target build phases, and Swift Package Manager integrations.</li>
  <li><code>Info.plist</code>: Runtime configuration dictionary containing the bundle name, orientation locks, 120Hz ProMotion display optimization (<code>CADisableMinimumFrameDurationOnPhone: true</code>), and permission usage descriptions (e.g. <code>NSCameraUsageDescription</code> for uploading documents to the vault).</li>
  <li><code>AppDelegate.swift</code>: Subclasses <code>FlutterAppDelegate</code> to manage iOS lifecycle events, background fetch, and push notification tokens.</li>
</ul>

<!-- ================= LIB/ DIRECTORY DEEP-DIVE ================= -->
<div class="page-break"></div>
<h1>5. Comprehensive Deep-Dive: <code>lib/</code> Architecture (All 49 Files)</h1>

<p>
The application code inside <code>lib/</code> strictly implements the <strong>Feature-First Clean Architecture</strong> pattern. Domain functionality is isolated into modular feature packages, while shared infrastructure is consolidated under <code>core/</code> and <code>shared/</code>.
</p>

<h2>5.1 Application Bootstrap &amp; Routing</h2>
<table>
  <thead>
    <tr>
      <th style="width: 25%;">File Path</th>
      <th style="width: 25%;">Classes / Definitions</th>
      <th style="width: 50%;">Functional Responsibility &amp; Role</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>lib/main.dart</code></td>
      <td><code>void main() async</code></td>
      <td>
        Application entry point. Initializes Flutter engine bindings (<code>WidgetsFlutterBinding.ensureInitialized()</code>), enables transparent edge-to-edge system navigation bars, and wraps the app in a root <code>ProviderScope</code> to initialize Riverpod's state tree.
      </td>
    </tr>
    <tr>
      <td><code>lib/app.dart</code></td>
      <td><code>FFOverseasApp</code></td>
      <td>
        Root <code>MaterialApp.router</code> widget. Watches <code>routerProvider</code> from GoRouter, applies <code>AppTheme.lightTheme</code> and <code>AppTheme.darkTheme</code>, and binds system dark/light mode listeners.
      </td>
    </tr>
    <tr>
      <td><code>lib/core/router/route_names.dart</code></td>
      <td><code>AppRoutes</code></td>
      <td>
        Type-safe constant registry of all URL paths and route names (e.g. <code>/login</code>, <code>/dashboard</code>, <code>/universities/:id</code>, <code>/vault</code>, <code>/visa</code>). Prevents hardcoded magic strings across navigation calls.
      </td>
    </tr>
    <tr>
      <td><code>lib/core/router/app_router.dart</code></td>
      <td><code>routerProvider</code>, NavigatorKeys</td>
      <td>
        Declarative GoRouter setup. Implements an <strong>Authentication Redirect Guard</strong>: unauthenticated requests to protected screens are routed to <code>/login</code>; authenticated visits to auth screens redirect to <code>/dashboard</code>. Implements <code>StatefulShellRoute.indexedStack</code> to maintain page state across the 5 bottom navigation tabs.
      </td>
    </tr>
  </tbody>
</table>

<h2>5.2 Core Infrastructure (<code>lib/core/</code>)</h2>
<table>
  <thead>
    <tr>
      <th style="width: 28%;">File Path</th>
      <th style="width: 22%;">Exported Symbols</th>
      <th style="width: 50%;">Technical Responsibility</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>core/constants/api_constants.dart</code></td>
      <td><code>ApiConstants</code></td>
      <td>
        Dynamic network endpoints. Switches automatically between local dev URLs (<code>10.0.2.2:8080</code> for Rust, <code>10.0.2.2:8000</code> for Python) and production cloud URLs (<code>api.ffoverseas.in</code>, <code>catalog.ffoverseas.in</code>). Holds API gateway keys and header constants.
      </td>
    </tr>
    <tr>
      <td><code>core/constants/app_constants.dart</code></td>
      <td><code>AppConstants</code></td>
      <td>
        Storage keys, connect/receive timeouts (15s/20s), WebSocket ping intervals (30s), pagination page sizes (20), and file upload limits (25MB for PDFs, 5MB for images).
      </td>
    </tr>
    <tr>
      <td><code>core/constants/color_constants.dart</code></td>
      <td><code>AppColors</code></td>
      <td>
        Unified design system color tokens: Primary Royal Blue (<code>#1E40AF</code>), Amber Accent (<code>#F59E0B</code>), semantic status colors (Success, Warning, Error), glassmorphic fills, and gradients.
      </td>
    </tr>
    <tr>
      <td><code>core/errors/exceptions.dart</code></td>
      <td><code>AppException</code> &amp; subclasses</td>
      <td>
        Low-level exception classes thrown by network, storage, or WebSocket layers (e.g. <code>ApiException</code>, <code>UnauthorizedException</code>, <code>NetworkException</code>, <code>RateLimitException</code>).
      </td>
    </tr>
    <tr>
      <td><code>core/errors/failures.dart</code></td>
      <td><code>Failure</code> &amp; subclasses</td>
      <td>
        Domain-level failure representations for Clean Architecture error handling, with factory constructors mapping 1:1 from <code>AppException</code>.
      </td>
    </tr>
    <tr>
      <td><code>core/network/api_key_interceptor.dart</code></td>
      <td><code>ApiKeyInterceptor</code></td>
      <td>
        Dio interceptor injecting required gateway headers: <code>x-orbit-api-key</code>, <code>x-client-platform</code>, and a unique 32-character persistent device fingerprint.
      </td>
    </tr>
    <tr>
      <td><code>core/network/auth_interceptor.dart</code></td>
      <td><code>AuthInterceptor</code></td>
      <td>
        Queued Dio interceptor. Automatically injects <code>Authorization: Bearer &lt;token&gt;</code> on protected routes. On HTTP 401 Unauthorized, pauses the request queue, invokes <code>/api/auth/refresh</code> to rotate tokens, saves new tokens, and retries the original request seamlessly.
      </td>
    </tr>
    <tr>
      <td><code>core/network/dio_client.dart</code></td>
      <td><code>DioClient</code>, Dio providers</td>
      <td>
        Central HTTP networking service. Configures twin Dio instances (<code>rustDio</code> and <code>pythonDio</code>), provides typed helper methods (<code>get</code>, <code>post</code>, <code>uploadFile</code>, <code>downloadFile</code>) and translates <code>DioException</code> into typed <code>AppException</code>s.
      </td>
    </tr>
    <tr>
      <td><code>core/network/websocket_client.dart</code></td>
      <td><code>WebSocketClient</code></td>
      <td>
        Production-grade WebSocket manager for real-time counselor chat. Features token authentication query param, subprotocol <code>orbit-chat-v1</code>, 30s ping/pong keep-alive heartbeat, automatic exponential backoff reconnection with random jitter, and stream controllers for live messages.
      </td>
    </tr>
    <tr>
      <td><code>core/storage/secure_storage_service.dart</code></td>
      <td><code>SecureStorageService</code></td>
      <td>
        Encrypted key-value persistence backed by Android Keystore and iOS Keychain. Stores access/refresh tokens, token expiry timestamps, device fingerprint, and cached user profile JSON.
      </td>
    </tr>
    <tr>
      <td><code>core/theme/app_theme.dart</code></td>
      <td><code>AppTheme</code></td>
      <td>
        Material 3 theme configuration defining light and dark themes, input decoration themes, elevated button styles, and navigation bar aesthetics.
      </td>
    </tr>
    <tr>
      <td><code>core/theme/text_styles.dart</code></td>
      <td><code>AppTextStyles</code></td>
      <td>
        Proportional typographic scales across display, headline, title, body, and label text styles with dynamic contrast adaptation.
      </td>
    </tr>
    <tr>
      <td><code>core/utils/validators.dart</code></td>
      <td><code>Validators</code></td>
      <td>
        Form validation utilities: RFC 5322 email validation, strong passwords (8+ chars, uppercase, symbol, number), international phone numbers, GPA (4.0/10.0 scale), language test scores (IELTS, TOEFL, PTE, Duolingo), and passport numbers.
      </td>
    </tr>
    <tr>
      <td><code>core/utils/formatters.dart</code></td>
      <td><code>Formatters</code></td>
      <td>
        Date/time formatting (<code>formatDate</code>, <code>timeAgo</code>), localized currency strings (<code>formatUsd</code>, <code>formatInr</code>, <code>formatGbp</code>), and human-readable file sizes (KB/MB).
      </td>
    </tr>
  </tbody>
</table>

<!-- ================= FEATURES & SCREENS ================= -->
<div class="page-break"></div>
<h2>5.3 Feature Modules &amp; Presentation Screens</h2>

<h3>Authentication Module (<code>lib/features/auth/</code>) — 100% Implemented &amp; Live</h3>
<p>
The authentication module provides end-to-end user onboarding and session management against the Rust backend:
</p>
<ul>
  <li><code>student_model.dart</code>: Represents the student entity (matching PostgreSQL schema) including preferences, verified status, and JSONB profile data.</li>
  <li><code>token_model.dart</code> &amp; <code>auth_response_model.dart</code>: Deserializes JWT access/refresh token pairs and login responses.</li>
  <li><code>auth_remote_data_source.dart</code>: Direct REST calls to <code>/api/auth/login</code>, <code>/api/auth/register</code>, <code>/api/auth/refresh</code>, <code>/api/students/me</code>, and <code>/api/auth/forgot-password</code>.</li>
  <li><code>auth_repository.dart</code>: Encapsulates network operations inside a <code>Result&lt;T&gt;</code> monad, saves tokens to encrypted secure storage, and manages user session clearing.</li>
  <li><code>auth_provider.dart</code> &amp; <code>auth_state.dart</code>: Riverpod <code>StateNotifier</code> managing authentication states (<code>AuthInitial</code>, <code>AuthLoading</code>, <code>AuthAuthenticated</code>, <code>AuthUnauthenticated</code>, <code>AuthError</code>). Automatically executes silent token validation on app boot.</li>
  <li><code>login_screen.dart</code>: Form validation, secure password reveal toggle, loading indicators, and error feedback.</li>
  <li><code>register_screen.dart</code>: A <strong>3-step animated registration wizard</strong> capturing: (1) Account credentials, (2) Personal details, and (3) Study preferences (target destination, degree level, intake season).</li>
  <li><code>forgot_password_screen.dart</code>: Email-based password reset workflow with success confirmation cards.</li>
</ul>

<h3>Student Dashboard &amp; Exploration Modules</h3>
<ul>
  <li><code>features/dashboard/presentation/screens/dashboard_screen.dart</code>: Home tab featuring student greeting, verified badge, 4-card statistics grid (Active Applications, Offers Received, Documents Verified, Visa Status), and quick-action shortcuts.</li>
  <li><code>features/universities/presentation/screens/universities_screen.dart</code>: Searchable international university directory with horizontal country filter chips (USA, UK, Canada, Australia, Germany, Ireland) and university cards highlighting QS ranking, acceptance rates, and tuition ranges.</li>
  <li><code>features/universities/presentation/screens/university_detail_screen.dart</code>: Detailed university view with hero header, campus information, program listings, and "Apply Now" action.</li>
</ul>

<h3>Applications, Vault, Chat &amp; Student Tools Modules</h3>
<ul>
  <li><code>features/applications/presentation/screens/applications_screen.dart</code>: Tracks active applications with status badges (Draft, Submitted, Under Review, Accepted) and progress percentage bars.</li>
  <li><code>features/applications/presentation/screens/application_detail_screen.dart</code>: Shows vertical 4-stage pipeline progression (Submission &rarr; Verification &rarr; University Review &rarr; Decision).</li>
  <li><code>features/applications/presentation/screens/new_application_screen.dart</code>: Multi-field wizard to initiate a new university application.</li>
  <li><code>features/chat/presentation/screens/chat_list_screen.dart</code>: Messaging hub displaying the AI Study Advisor banner alongside assigned human counselor conversations with unread badges.</li>
  <li><code>features/chat/presentation/screens/chat_room_screen.dart</code>: Real-time 1-on-1 chat interface with message bubbles, counselor online presence, timestamps, and attachment composer.</li>
  <li><code>features/chat/presentation/screens/ai_chat_screen.dart</code>: Conversational AI interface for SOP drafting assistance, university eligibility checks, and scholarship guidance.</li>
  <li><code>features/profile/presentation/screens/profile_screen.dart</code>: Student profile hub with profile completion meter and navigation links to tools.</li>
  <li><code>features/profile/presentation/screens/vault_screen.dart</code>: Secure document locker for Passports, Transcripts, IELTS scores, and Bank Solvency certificates with file status indicators.</li>
  <li><code>features/profile/presentation/screens/visa_screen.dart</code>: Interactive destination visa checklist (e.g. US F-1: I-20, SEVIS I-901 fee, DS-160, Embassy appointment, Financial proofs).</li>
  <li><code>features/profile/presentation/screens/consultation_screen.dart</code>: Calendar booking screen for 1-on-1 counselor appointments.</li>
  <li><code>features/profile/presentation/screens/refer_screen.dart</code>: Student referral program screen with unique referral code display and native share sheet triggering.</li>
  <li><code>features/profile/presentation/screens/change_password_screen.dart</code>: Authenticated security screen for credential rotation.</li>
</ul>

<h2>5.4 Shared UI Widgets (<code>lib/shared/widgets/</code>)</h2>
<ul>
  <li><code>app_scaffold.dart</code>: The 5-tab indexed navigation shell wrapping <code>StatefulNavigationShell</code> from GoRouter.</li>
  <li><code>country_flag.dart</code>: High-efficiency widget converting 2-letter ISO country codes into Unicode regional flag emojis.</li>
  <li><code>status_badge.dart</code>: Reusable status pill badge with standardized colors and indicator dots.</li>
  <li><code>empty_state_widget.dart</code>: Configurable empty view placeholder with illustrations and CTA buttons.</li>
  <li><code>error_widget.dart</code>: Standardized error view featuring error details and an automatic retry callback.</li>
  <li><code>loading_widget.dart</code>: Contains smooth shimmer loading skeletons (<code>ShimmerLoadingCard</code>, <code>ShimmerBox</code>) matching dark/light mode.</li>
</ul>

<!-- ================= HOW FLUTTER WORKS ================= -->
<div class="page-break"></div>
<h1>6. How Flutter Works Under the Hood: Core Machinery</h1>

<p>
To build scalable, high-performance Flutter applications, developers must understand the runtime architecture that transforms declarative Dart code into native hardware-accelerated pixels.
</p>

<h2>6.1 The Three Trees: Widget, Element, and RenderObject</h2>
<p>
Flutter maintains three parallel tree structures simultaneously:
</p>

<div class="diagram-container">
  <svg viewBox="0 0 650 140" style="width: 100%; max-width: 620px; height: auto;">
    <!-- Widget Tree -->
    <rect x="10" y="20" width="180" height="100" rx="8" fill="#eff6ff" stroke="#3b82f6" stroke-width="1.5"/>
    <text x="100" y="45" fill="#1e40af" font-size="11" font-weight="bold" text-anchor="middle" font-family="sans-serif">1. Widget Tree</text>
    <text x="100" y="65" fill="#475569" font-size="8" text-anchor="middle" font-family="sans-serif">Immutable Blueprints</text>
    <text x="100" y="85" fill="#64748b" font-size="7.5" text-anchor="middle" font-family="sans-serif">Container → Padding → Text</text>
    <text x="100" y="105" fill="#2563eb" font-size="7.5" font-weight="bold" text-anchor="middle" font-family="sans-serif">Cheap • Destroyed &amp; Recreated</text>

    <!-- Arrow 1 -->
    <line x1="195" y1="70" x2="235" y2="70" stroke="#64748b" stroke-width="2" marker-end="url(#arrowhead)"/>

    <!-- Element Tree -->
    <rect x="240" y="20" width="180" height="100" rx="8" fill="#f0fdf4" stroke="#22c55e" stroke-width="1.5"/>
    <text x="330" y="45" fill="#166534" font-size="11" font-weight="bold" text-anchor="middle" font-family="sans-serif">2. Element Tree</text>
    <text x="330" y="65" fill="#475569" font-size="8" text-anchor="middle" font-family="sans-serif">Lifecycle &amp; Persistent State</text>
    <text x="330" y="85" fill="#64748b" font-size="7.5" text-anchor="middle" font-family="sans-serif">ComponentElement / RenderElement</text>
    <text x="330" y="105" fill="#16a34a" font-size="7.5" font-weight="bold" text-anchor="middle" font-family="sans-serif">Mutable Backbone • Diffing Engine</text>

    <!-- Arrow 2 -->
    <line x1="425" y1="70" x2="465" y2="70" stroke="#64748b" stroke-width="2" marker-end="url(#arrowhead)"/>

    <!-- RenderObject Tree -->
    <rect x="470" y="20" width="170" height="100" rx="8" fill="#fffbeb" stroke="#f59e0b" stroke-width="1.5"/>
    <text x="555" y="45" fill="#92400e" font-size="11" font-weight="bold" text-anchor="middle" font-family="sans-serif">3. Render Tree</text>
    <text x="555" y="65" fill="#475569" font-size="8" text-anchor="middle" font-family="sans-serif">Layout &amp; Painting</text>
    <text x="555" y="85" fill="#64748b" font-size="7.5" text-anchor="middle" font-family="sans-serif">RenderPadding → RenderParagraph</text>
    <text x="555" y="105" fill="#d97706" font-size="7.5" font-weight="bold" text-anchor="middle" font-family="sans-serif">Heavyweight • Draws Pixels</text>
  </svg>
</div>

<ul>
  <li><strong>Widget Tree (Immutable Configuration):</strong> Lightweight objects holding configuration parameters. When UI updates occur, widgets are instantiated and discarded rapidly with negligible memory overhead.</li>
  <li><strong>Element Tree (The Diffing Engine):</strong> Elements persist across frames. When a widget rebuilds, Flutter compares the old and new widget using <code>Widget.canUpdate()</code>. If runtime type and key match, the existing Element is updated; otherwise, the subtree is rebuilt.</li>
  <li><strong>RenderObject Tree (Layout &amp; Painting):</strong> Handles physical geometry, constraints, sizing, and painting. Flutter uses <strong>One-Pass Layout</strong>: Constraints flow down, Sizes flow up, and Parents position children.</li>
</ul>

<h2>6.2 State Lifecycle &amp; BuildContext</h2>
<p>
<strong><code>BuildContext</code> is literally the <code>Element</code> itself</strong> representing the widget's location in the global tree hierarchy. It allows ancestor lookups like <code>Theme.of(context)</code> and <code>MediaQuery.of(context)</code>.
</p>

<div class="grid-2">
  <div class="card">
    <div class="card-title">StatefulWidget Complete Lifecycle</div>
    <ol style="font-size: 8pt; margin: 0; padding-left: 16px;">
      <li><code>initState()</code>: Called exactly once when inserted into the tree.</li>
      <li><code>didChangeDependencies()</code>: Triggered on dependency changes (e.g. InheritedWidget/Theme).</li>
      <li><code>build(BuildContext)</code>: Computes the widget subtree; called repeatedly on updates.</li>
      <li><code>didUpdateWidget(oldWidget)</code>: Fires when parent rebuilds with new config.</li>
      <li><code>deactivate()</code>: Temporarily removed from the tree.</li>
      <li><code>dispose()</code>: Permanent destruction. Must cancel streams, timers, and controllers!</li>
    </ol>
  </div>
  <div class="card">
    <div class="card-title">Hot Reload vs. Hot Restart</div>
    <ul style="font-size: 8pt; margin: 0; padding-left: 16px;">
      <li><strong>Hot Reload (~200ms):</strong> Injects updated Dart source into the running Dart VM isolate. Rebuilds the widget tree while <em>preserving in-memory state</em> (form inputs, scroll position).</li>
      <li><strong>Hot Restart (~1.5s):</strong> Re-initializes the Dart isolate, clears all heap memory, and runs <code>main()</code> from scratch.</li>
      <li><strong>When Hot Restart is Required:</strong> Modifying global/static variables, editing <code>initState()</code> logic, adding assets to <code>pubspec.yaml</code>, or changing native Android/iOS files.</li>
    </ul>
  </div>
</div>

<!-- ================= STEP-BY-STEP DEVELOPMENT GUIDE ================= -->
<div class="page-break"></div>
<h1>7. How to Start Building in Flutter: Step-by-Step Developer Guide</h1>

<p>
This section provides a practical, concrete guide for onboarding developers to begin building out features in <code>FF_Overseas_Client_app</code>.
</p>

<h2>Step 1: Environment Verification &amp; Project Setup</h2>
<pre><code># 1. Verify Flutter & Dart SDK installations
flutter doctor -v

# 2. Navigate to workspace
cd /media/rishi/Ubuntu/Reddy/FF_Overseas_Client_app

# 3. Resolve all dependencies
flutter pub get

# 4. Verify connected devices or start an Android Emulator
flutter devices

# 5. Launch the application in debug mode
flutter run -d emulator-5554</code></pre>

<h2>Step 2: Concrete Recipe — Implementing a New Feature (e.g. Scholarships)</h2>
<p>
To illustrate how the Clean Architecture and Riverpod patterns operate in this codebase, here is the complete 5-layer workflow to add a new <strong>Scholarships</strong> feature:
</p>

<h3>1. Data Model (<code>features/scholarships/data/models/scholarship_model.dart</code>)</h3>
<pre><code>class Scholarship {
  final String id;
  final String title;
  final String providerName;
  final double amount;
  final String currency;
  final DateTime deadline;

  const Scholarship({
    required this.id,
    required this.title,
    required this.providerName,
    required this.amount,
    required this.currency,
    required this.deadline,
  });

  factory Scholarship.fromJson(Map&lt;String, dynamic&gt; json) =&gt; Scholarship(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    providerName: json['provider_name'] as String? ?? '',
    amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    currency: json['currency'] as String? ?? 'USD',
    deadline: DateTime.tryParse(json['deadline'] as String? ?? '') ?? DateTime.now(),
  );
}</code></pre>

<h3>2. Remote Data Source (<code>features/scholarships/data/datasources/scholarship_remote_data_source.dart</code>)</h3>
<pre><code>import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../models/scholarship_model.dart';

final scholarshipRemoteDataSourceProvider = Provider&lt;ScholarshipRemoteDataSource&gt;((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ScholarshipRemoteDataSource(dioClient: dioClient);
});

class ScholarshipRemoteDataSource {
  final DioClient _dioClient;
  ScholarshipRemoteDataSource({required DioClient dioClient}) : _dioClient = dioClient;

  Future&lt;List&lt;Scholarship&gt;&gt; getScholarships() async {
    // Queries the Python FastAPI catalog service
    final response = await _dioClient.get('/api/v1/scholarships', usePythonBackend: true);
    final list = response.data as List&lt;dynamic&gt;;
    return list.map((e) =&gt; Scholarship.fromJson(e as Map&lt;String, dynamic&gt;)).toList();
  }
}</code></pre>

<div class="page-break"></div>
<h3>3. Repository with <code>Result&lt;T&gt;</code> (<code>features/scholarships/data/repositories/scholarship_repository.dart</code>)</h3>
<pre><code>import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../auth/data/repositories/auth_repository.dart'; // Reuses Result&lt;T&gt;
import '../datasources/scholarship_remote_data_source.dart';
import '../models/scholarship_model.dart';

final scholarshipRepositoryProvider = Provider&lt;ScholarshipRepository&gt;((ref) {
  final ds = ref.watch(scholarshipRemoteDataSourceProvider);
  return ScholarshipRepository(dataSource: ds);
});

class ScholarshipRepository {
  final ScholarshipRemoteDataSource _dataSource;
  ScholarshipRepository({required ScholarshipRemoteDataSource dataSource}) : _dataSource = dataSource;

  Future&lt;Result&lt;List&lt;Scholarship&gt;&gt;&gt; getScholarships() async {
    try {
      final items = await _dataSource.getScholarships();
      return Result.success(items);
    } on AppException catch (e) {
      return Result.error(ApiFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ApiFailure(message: 'Failed to fetch scholarships: $e'));
    }
  }
}</code></pre>

<h3>4. Presentation State &amp; Riverpod Notifier (<code>features/scholarships/presentation/providers/</code>)</h3>
<pre><code>final scholarshipProvider = StateNotifierProvider&lt;ScholarshipNotifier, ScholarshipState&gt;((ref) {
  final repo = ref.watch(scholarshipRepositoryProvider);
  return ScholarshipNotifier(repository: repo);
});

class ScholarshipNotifier extends StateNotifier&lt;ScholarshipState&gt; {
  final ScholarshipRepository _repository;
  ScholarshipNotifier({required ScholarshipRepository repository})
      : _repository = repository, super(const ScholarshipInitial()) {
    fetchScholarships();
  }

  Future&lt;void&gt; fetchScholarships() async {
    state = const ScholarshipLoading();
    final result = await _repository.getScholarships();
    result.when(
      success: (items) =&gt; state = ScholarshipLoaded(scholarships: items),
      error: (fail) =&gt; state = ScholarshipError(message: fail.message),
    );
  }
}</code></pre>

<h3>5. Route Registration</h3>
<p>
Register the screen path in <code>lib/core/router/route_names.dart</code> and add the <code>GoRoute</code> builder inside <code>lib/core/router/app_router.dart</code>.
</p>

<!-- ================= PRODUCTION BUILDS ================= -->
<div class="page-break"></div>
<h1>8. Testing Strategies &amp; Production Release Pipelines</h1>

<h2>8.1 Automated Quality Assurance</h2>
<ul>
  <li><strong>Unit Tests (<code>test/unit/</code>):</strong> Test models (JSON parsing and serialization), repository error-handling boundaries, and state notifier state transitions in isolation.</li>
  <li><strong>Widget Tests (<code>test/widget/</code>):</strong> Verify UI component rendering, button click callbacks, and empty/error state layouts by overriding Riverpod providers inside <code>ProviderScope(overrides: [...])</code>.</li>
  <li><strong>Integration Tests:</strong> End-to-end tests validating user registration, login token persistence, and navigation flow across screens.</li>
</ul>

<h2>8.2 Production Build Generation</h2>

<table>
  <thead>
    <tr>
      <th style="width: 25%;">Target Artifact</th>
      <th style="width: 45%;">Compilation Command</th>
      <th style="width: 30%;">Output Destination</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Google Play Bundle (AAB)</strong></td>
      <td>
        <code>flutter build appbundle --release --obfuscate --split-debug-info=build/symbols</code>
      </td>
      <td><code>build/app/outputs/bundle/release/app-release.aab</code></td>
    </tr>
    <tr>
      <td><strong>Split Architecture APKs</strong></td>
      <td>
        <code>flutter build apk --release --split-per-abi</code>
      </td>
      <td><code>build/app/outputs/flutter-apk/app-arm64-v8a-release.apk</code></td>
    </tr>
    <tr>
      <td><strong>Apple iOS IPA</strong></td>
      <td>
        <code>flutter build ipa --release --export-method app-store</code>
      </td>
      <td><code>build/ios/archive/Runner.xcarchive</code></td>
    </tr>
  </tbody>
</table>

<div class="callout callout-tip">
  <div class="callout-icon">💡</div>
  <div>
    <strong>Obfuscation &amp; Symbol Stripping:</strong> Always pass <code>--obfuscate --split-debug-info=...</code> on production builds. This obfuscates Dart identifiers (preventing reverse engineering of API endpoints and models) and slashes binary download sizes by stripping symbol tables out of the APK/AAB into separate debug symbol files.
  </div>
</div>

<h1>9. Implementation Status &amp; Actionable Roadmap</h1>

<table>
  <thead>
    <tr>
      <th style="width: 22%;">System / Feature</th>
      <th style="width: 15%;">Status</th>
      <th style="width: 38%;">What is Already Implemented</th>
      <th style="width: 25%;">Immediate Next Action</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Core Infrastructure</td>
      <td><span class="badge badge-auth">100% Complete</span></td>
      <td>Dual Dio HTTP clients, API key interceptor, JWT token refresher, secure storage, Material 3 themes.</td>
      <td>Add <code>INTERNET</code> permission to <code>src/main/AndroidManifest.xml</code>.</td>
    </tr>
    <tr>
      <td>Authentication</td>
      <td><span class="badge badge-auth">100% Complete</span></td>
      <td>Full login, 3-step registration wizard, password reset, token rotation, profile auto-fetch.</td>
      <td>Connect Google / Apple OAuth (if desired).</td>
    </tr>
    <tr>
      <td>Navigation Shell</td>
      <td><span class="badge badge-auth">100% Complete</span></td>
      <td>5-tab GoRouter shell with persistent state and auth guards.</td>
      <td>Wire badge count indicators on chat tab.</td>
    </tr>
    <tr>
      <td>Real-Time Chat Engine</td>
      <td><span class="badge badge-ui">Core Built</span></td>
      <td>WebSocket client with 30s heartbeat, exponential backoff, subprotocols, and message models.</td>
      <td>Connect <code>WebSocketClient</code> streams to <code>ChatRoomScreen</code>.</td>
    </tr>
    <tr>
      <td>Universities Catalog</td>
      <td><span class="badge badge-ui">UI Ready</span></td>
      <td>Directory list, filter chips, QS rankings, detail screen with hero header.</td>
      <td>Implement <code>UniversityRemoteDataSource</code> hitting Python backend.</td>
    </tr>
    <tr>
      <td>Applications Pipeline</td>
      <td><span class="badge badge-ui">UI Ready</span></td>
      <td>Application cards, status badges, 4-stage pipeline timeline view.</td>
      <td>Implement <code>ApplicationRemoteDataSource</code> hitting Rust backend.</td>
    </tr>
    <tr>
      <td>Document Vault</td>
      <td><span class="badge badge-ui">UI Ready</span></td>
      <td>Document categories list, file metadata, status chips, upload triggers.</td>
      <td>Connect <code>file_picker</code> and <code>DioClient.uploadFile</code> to <code>/api/documents/upload</code>.</td>
    </tr>
    <tr>
      <td>Visa &amp; Consultations</td>
      <td><span class="badge badge-ui">UI Ready</span></td>
      <td>Interactive checklist tracker, appointment booking form, refer &amp; earn share button.</td>
      <td>Bind to student consultation and visa progress API endpoints.</td>
    </tr>
  </tbody>
</table>

<br>
<p style="text-align: center; color: #64748b; font-size: 8pt; margin-top: 20px;">
  — End of Specification • Fly &amp; Flourish Overseas Engineering Team —
</p>

</body>
</html>
"""

# Write HTML file
html_path = '/tmp/flutter_architecture_guide.html'
with open(html_path, 'w', encoding='utf-8') as f:
    f.write(html_content)

print(f"HTML written to {html_path} ({len(html_content)} bytes)")

# Output PDF path
pdf_path = '/media/rishi/Ubuntu/Reddy/FF_Overseas_Client_app/FF_Overseas_Flutter_Architecture_and_Guide.pdf'

# Execute Chrome Headless PDF generation
cmd = [
    'google-chrome',
    '--headless',
    '--disable-gpu',
    '--no-sandbox',
    f'--print-to-pdf={pdf_path}',
    '--no-pdf-header-footer',
    html_path
]

print("Executing Chrome headless PDF generation...")
result = subprocess.run(cmd, capture_output=True, text=True)

if result.returncode == 0:
    size = os.path.getsize(pdf_path)
    print(f"SUCCESS: PDF successfully generated at {pdf_path}")
    print(f"File size: {size / 1024:.2f} KB")
else:
    print(f"ERROR: Chrome exited with code {result.returncode}")
    print("Stderr:", result.stderr)
    print("Stdout:", result.stdout)
    sys.exit(1)
