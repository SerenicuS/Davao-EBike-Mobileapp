
# Project Blueprint

## Overview

This document outlines the plan to connect a Flutter application to an existing Firebase project. The goal is to enable real-time data synchronization between a web admin panel and this mobile app using Firestore.

## Current Goal

Connect the Flutter application to the Firebase project with ID `studio-5550252654-6d40c`.

## Plan

1.  **Add Firebase Dependencies:** Add `firebase_core`, `cloud_firestore`, and `firebase_auth` to `pubspec.yaml`.
2.  **Configure Firebase:**
    *   Add server configurations to `.idx/mcp.json`.
    *   Run `flutterfire configure` to connect to the Firebase project.
3.  **Initialize Firebase:** Modify `lib/main.dart` to initialize Firebase.
4.  **Create Proof-of-Concept:**
    *   Implement anonymous sign-in.
    *   Use a `StreamBuilder` to listen to the `/bikes` collection.
    *   Display bike data in a `ListView`.
