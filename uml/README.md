# CalFit UML Diagrams

This folder contains comprehensive UML diagrams for the CalFit application, organized by diagram type.

## 📁 Folder Structure

### 🔄 **State Chart Diagrams** (`state-chart/`)
- **Purpose**: Show system behavior and state transitions
- **Content**: 7 focused state diagrams covering all major components
- **Format**: PNG images + Mermaid source files (.mmd)

### ⏭️ **Sequence Diagrams** (`sequence/`)
- **Purpose**: Show interaction flows between system components
- **Content**: Complete user journey sequence diagrams
- **Format**: PNG images + Mermaid source files (.mmd) + Markdown documentation

## 🎯 **Diagram Overview**

### State Chart Diagrams
1. **App Initialization** - Startup and authentication flow
2. **Authentication Flow** - Login, registration, email verification
3. **Food Logging Main** - Multi-modal food entry system
4. **Food Recognition AI** - AI-powered food recognition with fallbacks
5. **Streak Achievement System** - Gamification and motivation
6. **Goal Setting BMR** - Goal calculation and management
7. **Offline Sync System** - Data synchronization and conflict resolution

### Sequence Diagrams
1. **Authentication Flow** - User registration and login process
2. **Food Recognition Flow** - Photo-based food logging with AI
3. **Barcode Scanning Flow** - Product lookup and entry
4. **Goal Tracking Flow** - Goal setting and progress monitoring

## 🔧 **Usage**

- **Development**: Reference for implementation
- **Documentation**: System architecture overview
- **Testing**: State coverage and interaction flows
- **Onboarding**: Visual system understanding

## 📊 **Key Architecture Patterns**

- **Offline-First Design**: Local storage with cloud sync
- **Multi-Modal Input**: Photo, barcode, manual entry
- **Gamification**: Streak tracking and achievements
- **API Integration**: Cascading fallback strategies
- **Error Handling**: Comprehensive recovery mechanisms

Each folder contains detailed README files with specific information about the diagrams contained within.