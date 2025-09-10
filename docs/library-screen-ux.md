# Library Screen - UX Documentation

## Purpose & User Goals

The Library screen serves as the user's personal book management hub, enabling efficient organization, discovery, and access to their reading collection.

### Primary User Goals
- **Quick Access**: Find and open books with minimal cognitive load
- **Collection Management**: Add, organize, and remove books efficiently  
- **Progress Tracking**: Understand reading progress across their collection
- **Book Discovery**: Rediscover books they want to return to

## User Interaction Patterns

### Entry Points
1. **App Launch**: Library is the default landing screen
2. **From Reading**: Left edge swipe gesture or temporary control overlay
3. **From Conversations**: Navigation breadcrumb or back gesture
4. **Deep Links**: Direct access from external apps or notifications

### Core Interactions

#### Book Addition Flow
**Trigger**: User wants to add new books to their collection

**Primary Path**:
1. Tap "Add Book" action (prominently placed)
2. Choose import method:
   - Files app integration
   - Drag & drop from other apps
   - Cloud storage connection (iCloud, Dropbox, etc.)
3. Select book file(s)
4. **Metadata extraction attempt** (success varies by format):
   - **EPUB**: Title/author often available from embedded metadata
   - **PDF**: Title/author frequently missing or unreliable (falls back to filename)
   - **Cover**: Generated from first page if no embedded cover found
5. **Manual metadata editing** opportunity with pre-filled suggestions
6. Confirmation and book appears in library with visual feedback


#### Book Management Flow
**Trigger**: User wants to organize or remove books

**Organization Actions**:
- Long press on book → context menu appears
- Options: Move to folder, Add tags, Mark as favorite, Delete
- Drag & drop for folder organization
- Batch selection for multiple book operations

**Deletion Flow**:
1. Select book(s) for deletion
2. Confirmation dialog with book title(s) shown
3. Option to delete from device only or permanently
4. Undo option available for 10 seconds after deletion

**Search & Filter**:
- Real-time search as user types
- Filter by: Recently read, Favorites, Tags, Progress status
- Sort options: Title, Author, Date added, Last read, Progress

### Information Architecture

#### Visual Hierarchy
1. **Primary**: Book covers and titles (largest visual weight)
2. **Secondary**: Author names, reading progress indicators
3. **Tertiary**: Last read date, file size, tags

#### Layout Patterns
- **Grid View** (default): Emphasizes book covers, efficient space usage
- **List View**: Detailed information, better for large collections
- **Recently Read**: Horizontal carousel at top for quick access

#### Content Organization
- **Smart Collections**: 
  - Recently Read (auto-generated)
  - Currently Reading (books with progress)
- **Search Results**: Dynamic collection based on query

## Micro-Interactions & Feedback

### Visual Feedback
- **Book Selection**: Subtle scale animation and shadow
- **Import Progress**: Progress bar with book count
- **Delete Confirmation**: Book fades out with slide animation
- **Search**: Smooth filtering animation as results update

### Haptic Feedback
- **Book Selection**: Light haptic tap
- **Long Press Menu**: Medium haptic feedback
- **Delete Action**: Warning haptic pattern
- **Import Success**: Success haptic confirmation

### Loading States
- **Library Loading**: Skeleton screens showing book placeholders
- **Metadata Extraction**: Spinner on book cover during processing
- **Large Collections**: Progressive loading with scroll-triggered fetching

## Navigation Patterns

### Primary Navigation
- **Reading Transition**: Smooth slide transition to reading screen (auto-hides library navigation)
- **Return from Reading**: Accessible via left edge swipe gesture or reading control overlay
- **Cross-Screen Flow**: Gesture-based navigation maintains reading focus
- **Deep Navigation**: iOS standard navigation stack with clear back paths

### Secondary Navigation
- **Search**: Pull-down to reveal search bar
- **Filters**: Slide-up sheet with filter options
- **Collections**: Side navigation or dedicated section

### Deep Navigation
- **Book Details**: Slide-up sheet or push navigation
- **Edit Mode**: Clear visual distinction with batch selection
- **Settings**: Access through navigation bar or context menu

## Error States & Recovery

### Empty States
- **No Books**: Welcome message with clear add book action
- **Search No Results**: Helpful message with suggestions to modify search
- **Filtered No Results**: Clear current filters action

### Error Handling
- **Import Failure**: Clear error message with retry option
- **Corrupted Files**: Warning with option to remove or re-import
- **Storage Full**: Guidance to free up space or manage collection

### Metadata Handling Edge Cases
- **Missing Title**: Falls back to filename with option to edit
- **Missing Author**: Shows "Unknown Author" with easy edit access
- **Missing Cover**: 
  - Generates cover from first page (PDF) or first content image (EPUB)
  - Fallback to generic book cover with title overlay
  - User can manually set cover image
- **Bulk Import Metadata**: Simplified editing flow for multiple books with inconsistent metadata

### Data Recovery
- **Accidental Deletion**: Undo functionality with clear time limit
- **App Crashes**: Automatic recovery to last stable state
- **Sync Conflicts**: Clear resolution options for cloud storage

## Performance Considerations

### Responsiveness
- **Immediate Feedback**: All touches acknowledged within 100ms
- **Smooth Scrolling**: 60fps maintained even with large collections
- **Quick Search**: Results appear as user types (debounced)

### Memory Management
- **Lazy Loading**: Book covers loaded as they come into view
- **Image Caching**: Intelligent caching for frequently viewed books
- **Collection Virtualization**: Only render visible books in large collections

### Battery Optimization
- **Background Processing**: Metadata extraction only when app is active
- **Image Optimization**: Automatic downscaling for thumbnails
- **Network Efficiency**: Batch operations for cloud sync
