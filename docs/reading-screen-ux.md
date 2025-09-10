# Reading Screen - UX Documentation

## Purpose & User Goals

The Reading screen provides a distraction-free reading environment while seamlessly integrating AI-powered assistance for enhanced comprehension and analysis.

### Primary User Goals
- **Focused Reading**: Uninterrupted immersion in content
- **Contextual Understanding**: AI assistance for complex concepts or terms  
- **Seamless Interaction**: Natural transition between reading and AI help
- **Progress Tracking**: Visual awareness of reading advancement
- **Comfortable Experience**: Customizable reading environment

## Design Philosophy

### Distraction-Free Principles
1. **Minimal UI**: Only essential elements visible during reading
2. **Content First**: Maximum screen real estate for text
3. **Progressive Disclosure**: Features appear only when needed
4. **Tap-Based Interactions**: No swipe gestures that conflict with PDF reading
5. **Contextual Intelligence**: AI integration that enhances rather than interrupts

## User Interaction Patterns

### Entry & Exit Flow
**Entry**:
- From Library: Tap book → smooth transition to last read position

**Exit**:
- Back to Library: Center tap → temporary control overlay → Back button

### Core Reading Interactions

#### Basic Page Navigation
**Page/Section Movement**:
- **Tap Zones**: Left/right edge taps for page navigation
- **Swipe Gestures**: Horizontal swipes for page turns
- **Scroll**: Continuous scrolling for single-page documents
- **Jump Navigation**: Quick access to chapters/sections

**Visual Feedback**:
- Subtle page turn animation
- Progress indicator updates smoothly
- Loading states for large documents

#### Center Tap Navigation System
**Smart Context Behavior**:
- **No existing chats**: Shows temporary control overlay (progress, settings, back to library)
- **Existing chats**: Opens most recent chat overlay for immediate AI interaction
- **Auto-hide**: Control overlay disappears after 5 seconds of inactivity

**Control Overlay Contents**:
- Progress slider
- Chapter navigation  
- Settings access
- Back to Library button

### AI Integration System

#### Text Selection & Contextual Menu
**Text Selection Flow**:
1. **Selection Start**: Long press on text to begin selection
2. **Selection Refinement**: Drag handles to adjust selection boundaries  
3. **Smart Selection**: Auto-expand to complete sentences/paragraphs
4. **Contextual Menu**: Simple menu appears with two options

**Contextual Menu Options**:
- **Copy**: Standard iOS copy to clipboard
- **Ask AI**: Creates new chat with selected text as context

#### Chat Overlay Interface

**Entry Points to Chat**:
- **Method 1**: Text selection → "Ask AI" → new chat with context
- **Method 2**: Center tap → opens most recent chat (if exists)

**Chat Overlay Structure**:
```
┌─────────────────────────┐
│ ← Back   Chat 1 ⬇    × │ ← Header with navigation
├─────────────────────────┤
│ 📄 "Selected text..."   │ ← Context bubble (if from selection)
├─────────────────────────┤
│ 💬 User: Previous...    │ ← Full conversation history
│ 🤖 AI: Response...      │   (scrollable)
│ 💬 User: Follow up...   │
├─────────────────────────┤
│ [Type your message...] │ ← Always-ready input field
└─────────────────────────┘
```

**Header Navigation**:
- **Left**: Back to Book button (returns to exact reading position)
- **Center**: Chat dropdown for multiple conversations (when applicable)
- **Right**: Close button (×) for immediate exit

**Multi-Chat Management**:
- **Dropdown Menu**: Tap chat title in header to show all conversations
- **Chat Switching**: Each chat maintains scroll position and input state
- **New Chat Creation**: Option to start fresh conversation from any state

### Reading Environment Customization

#### Text Appearance Options
**Text Settings**:
- **Font Selection**: System fonts + reading-optimized options
- **Size Adjustment**: Pinch-to-zoom + discrete size controls
- **Line Spacing**: Multiple spacing options for comfort
- **Margins**: Adjustable margins for different screen sizes

**Visual Themes**:
- **Light Mode**: High contrast, comfortable for daylight reading
- **Dark Mode**: OLED-optimized for low-light environments  
- **Sepia Mode**: Warm tones for extended reading sessions

**Environmental Adaptation**:
- **Auto-brightness**: Integrates with iOS brightness controls
- **Blue Light Filtering**: Evening reading optimization
- **Focus Modes**: Integration with iOS Focus for distraction blocking

## Information Architecture

### UI States & Hierarchy

**Reading Mode (Default)**:
- Content only, minimal UI
- Tap center triggers smart context behavior
- Full screen dedicated to book content

**Control Mode (Temporary)**:
- Temporary overlay with navigation and settings
- Auto-hide after 5 seconds of inactivity
- Back to reading on any content interaction

**Selection Mode (Contextual)**:
- Text selection handles active
- Context menu with Copy and Ask AI options
- Immediate transition to reading or chat mode

**Chat Mode (Full-Screen)**:
- Full-screen overlay with complete conversation interface
- Multi-chat navigation when applicable
- Context preservation with selected text
- Quick exit back to exact reading position

### State Management

#### Reading Progress & Position
- **Position Tracking**: Character-level precision for exact resume
- **Auto-Save**: Reading position saved automatically every 30 seconds
- **Progress Visualization**: Non-intrusive progress indicator
- **Chapter Awareness**: Smart progress relative to current section

#### AI Context Management
- **Session Memory**: AI remembers context within reading session
- **Multiple Conversations**: Each chat maintains separate conversation history
- **Context Preservation**: Selected text context preserved in chat interface
- **State Persistence**: Active conversation state maintained when switching between chats

## Micro-Interactions & Feedback

### Reading Interactions
**Page Navigation**:
- **Visual**: Subtle slide animation between pages
- **Haptic**: Light feedback for page boundaries
- **Audio**: Optional page turn sound (user preference)

**Text Selection**:
- **Visual**: Highlight animation with smooth color transition
- **Haptic**: Medium feedback when selection begins
- **Feedback**: Real-time handle movement tracking

### AI Integration Feedback
**Text Selection to Chat Flow**:
1. **Text Highlight**: Selected text pulses briefly to confirm selection
2. **Menu Animation**: Contextual menu slides up smoothly
3. **Chat Transition**: Chat overlay slides up from bottom
4. **Context Display**: Selected text appears as context bubble in chat

**Chat Interactions**:
- **Input Focus**: Chat input automatically focuses for immediate typing
- **Typing Indicators**: Visual feedback when AI is processing response
- **Message Threading**: Clear visual distinction between user and AI messages
- **Smooth Transitions**: Seamless animations between different chat conversations

## Error States & Edge Cases

### Reading Errors
**Document Loading Issues**:
- **Corrupted Files**: Clear error message with library return option
- **Large Documents**: Progressive loading with user feedback
- **Memory Constraints**: Graceful degradation with page-by-page loading

**Navigation Edge Cases**:
- **Document Boundaries**: Clear indication at beginning/end
- **Missing Sections**: Graceful handling of incomplete documents
- **Invalid Positions**: Automatic recovery to valid reading position

### AI Integration Errors
**Network Failures**:
- **Offline Mode**: Clear indication that AI requires connection
- **Retry Mechanisms**: Easy retry with network restoration
- **Graceful Degradation**: Basic text tools available offline

**AI Processing Errors**:
- **Selection Issues**: Guidance for better text selection
- **Complex Queries**: Suggestions for breaking down requests
- **Rate Limiting**: User-friendly explanations and alternatives

## Performance Optimization

### Reading Performance
**Smooth Interactions**:
- **60fps Target**: Consistent frame rate during navigation
- **Tap Response**: <100ms acknowledgment for all touches
- **Selection Feedback**: Immediate visual response to text selection
- **Predictive Loading**: Next pages pre-rendered in background

**Memory Management**:
- **Efficient Rendering**: Text rendering with viewport optimization
- **Smart Caching**: Previously viewed pages cached intelligently

### AI Integration Performance
**Chat Overlay**:
- **Instant Presentation**: Overlay appears immediately
- **Input Focus**: Keyboard presentation without delay
- **Smooth Animations**: 60fps overlay transitions

**AI Response Handling**:
- **Loading States**: Clear indication that AI is processing
- **Streaming Responses**: Progressive AI response display when possible
- **Response Caching**: Previously analyzed passages cached for instant re-access

### Gesture Conflict Prevention
**Reading-First Design**:
- **No Swipe Navigation**: Avoids conflicts with PDF page turning and zoomed panning
- **Tap-Only Interactions**: All navigation uses explicit tap targets
- **Gesture Priority**: Reading gestures always take precedence over navigation

**Battery Optimization**:
- **Smart Processing**: AI analysis only when explicitly requested
- **Background Limits**: No AI processing when app is backgrounded
- **Network Efficiency**: Optimized payload sizes for AI requests

## Future Enhancement Considerations

### Advanced Chat Features
- **Voice Input**: Spoken questions about selected text
- **Cross-Chat Search**: Find discussions across all conversations  
- **Chat Export**: Export meaningful AI discussions for reference
- **Smart Chat Naming**: Auto-generated chat titles based on topic

### Reading Enhancement Opportunities
- **Proactive AI Suggestions**: AI identifies complex passages and offers help
- **Reading Analytics**: Personal reading patterns and insights
- **Cross-Book Conversations**: AI discussions that span multiple books
- **Learning Adaptation**: AI learns user's comprehension preferences and question patterns