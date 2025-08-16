// Forum JavaScript Enhancements for CinemaHub
// This file provides client-side functionality for the forum system

document.addEventListener('DOMContentLoaded', function () {
    // Initialize forum functionality
    initializeForum();
});

function initializeForum() {
    // File upload enhancement
    setupFileUpload();

    // Search enhancement
    setupSearch();

    // Filter enhancement
    setupFilter();

    // Form validation
    setupFormValidation();

    // Like button animations
    setupLikeAnimations();

    // Comment toggle enhancement
    setupCommentToggles();

    // Hashtag click functionality
    setupHashtagClicks();

    // Comment functionality
    setupCommentFunctionality();
}

// File upload functionality
function setupFileUpload() {
    const fileInputs = document.querySelectorAll('input[type="file"]');

    fileInputs.forEach(input => {
        input.addEventListener('change', function (e) {
            const file = e.target.files[0];
            if (file) {
                // Validate file type
                if (!validateImageFile(file)) {
                    alert('Please select a valid image file (JPG, PNG, GIF).');
                    this.value = '';
                    return;
                }

                // Validate file size (5MB limit)
                if (file.size > 5 * 1024 * 1024) {
                    alert('File size must be less than 5MB.');
                    this.value = '';
                    return;
                }

                // Show preview if it's a new post image
                if (this.id === 'ImageFileUpload' || this.id === 'NewImageFileUpload') {
                    showImagePreview(file, this);
                }
            }
        });
    });
}

function validateImageFile(file) {
    const validTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif'];
    return validTypes.includes(file.type);
}

function showImagePreview(file, input) {
    const reader = new FileReader();
    reader.onload = function (e) {
        // Create or update preview element
        let preview = document.getElementById('imagePreview');
        if (!preview) {
            preview = document.createElement('div');
            preview.id = 'imagePreview';
            preview.className = 'image-preview';
            preview.innerHTML = '<img src="" alt="Preview" style="max-width: 200px; border-radius: var(--border-radius); margin-top: 10px;" />';
            input.parentNode.appendChild(preview);
        }

        preview.querySelector('img').src = e.target.result;
        preview.style.display = 'block';
    };
    reader.readAsDataURL(file);
}

// Search functionality enhancement
function setupSearch() {
    const searchInput = document.getElementById('SearchTextBox');
    const searchBtn = document.getElementById('SearchButton');
    
    if (searchInput) {
        let searchTimeout;

        searchInput.addEventListener('input', function () {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(() => {
                // Trigger search after user stops typing for 500ms
                if (this.value.length >= 2 || this.value.length === 0) {
                    if (searchBtn) {
                        searchBtn.click();
                    }
                }
            }, 500);
        });

        // Add enter key support
        searchInput.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                e.preventDefault();
                if (searchBtn) {
                    searchBtn.click();
                }
            }
        });
    }

    // Add loading state to search button
    if (searchBtn) {
        searchBtn.addEventListener('click', function() {
            this.innerHTML = '<span class="loading-spinner"></span> Searching...';
            this.disabled = true;
            
            // Re-enable after a short delay
            setTimeout(() => {
                this.innerHTML = 'Search';
                this.disabled = false;
            }, 1000);
        });
    }
}

// Filter enhancement
function setupFilter() {
    const filterCategory = document.getElementById('FilterCategory');
    const filterSort = document.getElementById('FilterSort');
    const filterBtn = document.getElementById('FilterButton');
    const clearFilterBtn = document.getElementById('ClearFilterButton');
    const searchInput = document.getElementById('SearchTextBox');

    // Add visual feedback for filter changes
    if (filterCategory) {
        filterCategory.addEventListener('change', function() {
            highlightActiveFilter();
        });
    }

    if (filterSort) {
        filterSort.addEventListener('change', function() {
            highlightActiveFilter();
        });
    }

    // Add loading state to filter button
    if (filterBtn) {
        filterBtn.addEventListener('click', function() {
            this.innerHTML = '<span class="loading-spinner"></span> Applying...';
            this.disabled = true;
            
            // Re-enable after a short delay (simulating processing)
            setTimeout(() => {
                this.innerHTML = 'Apply Filter';
                this.disabled = false;
            }, 1000);
        });
    }

    // Add confirmation for clear filter
    if (clearFilterBtn) {
        clearFilterBtn.addEventListener('click', function(e) {
            const hasActiveFilter = (filterCategory && filterCategory.selectedIndex > 0) || 
                                   (filterSort && filterSort.selectedIndex > 0) ||
                                   (searchInput && searchInput.value.trim() !== '');
            
            if (hasActiveFilter) {
                if (!confirm('Are you sure you want to clear all filters and search?')) {
                    e.preventDefault();
                    return false;
                }
            }
        });
    }

    // Initialize filter highlighting
    highlightActiveFilter();
}

function highlightActiveFilter() {
    const filterCategory = document.getElementById('FilterCategory');
    const filterSort = document.getElementById('FilterSort');
    const searchInput = document.getElementById('SearchTextBox');
    const filterSection = document.querySelector('.filter-section');

    if (filterSection) {
        const hasActiveFilter = (filterCategory && filterCategory.selectedIndex > 0) || 
                               (filterSort && filterSort.selectedIndex > 0) ||
                               (searchInput && searchInput.value.trim() !== '');

        if (hasActiveFilter) {
            filterSection.classList.add('filter-active');
        } else {
            filterSection.classList.remove('filter-active');
        }
    }
}

// Form validation
function setupFormValidation() {
    const forms = document.querySelectorAll('.post-form, .edit-form');

    forms.forEach(form => {
        form.addEventListener('submit', function (e) {
            const titleInput = form.querySelector('input[placeholder*="title"], input[placeholder*="Title"]');
            const contentInput = form.querySelector('textarea');

            if (titleInput && contentInput) {
                if (titleInput.value.trim().length < 3) {
                    e.preventDefault();
                    alert('Title must be at least 3 characters long.');
                    titleInput.focus();
                    return false;
                }

                if (contentInput.value.trim().length < 10) {
                    e.preventDefault();
                    alert('Content must be at least 10 characters long.');
                    contentInput.focus();
                    return false;
                }
            }
        });
    });
}

// Like button animations
function setupLikeAnimations() {
    document.addEventListener('click', function (e) {
        if (e.target.classList.contains('like-btn') || e.target.closest('.like-btn')) {
            const likeBtn = e.target.classList.contains('like-btn') ? e.target : e.target.closest('.like-btn');

            // Add animation class
            likeBtn.classList.add('like-animation');

            // Remove animation class after animation completes
            setTimeout(() => {
                likeBtn.classList.remove('like-animation');
            }, 300);
        }
    });
}

// Comment toggle enhancement
function setupCommentToggles() {
    document.addEventListener('click', function (e) {
        if (e.target.classList.contains('comment-btn') || e.target.closest('.comment-btn')) {
            const commentBtn = e.target.classList.contains('comment-btn') ? e.target : e.target.closest('.comment-btn');
            const postItem = commentBtn.closest('.post-item');
            const commentsPanel = postItem.querySelector('.comments-section');

            if (commentsPanel) {
                // Smooth toggle animation
                if (commentsPanel.style.display === 'none' || commentsPanel.style.display === '') {
                    commentsPanel.style.display = 'block';
                    commentsPanel.style.opacity = '0';
                    commentsPanel.style.transform = 'translateY(-10px)';

                    setTimeout(() => {
                        commentsPanel.style.transition = 'all 0.3s ease';
                        commentsPanel.style.opacity = '1';
                        commentsPanel.style.transform = 'translateY(0)';
                    }, 10);
                } else {
                    commentsPanel.style.transition = 'all 0.3s ease';
                    commentsPanel.style.opacity = '0';
                    commentsPanel.style.transform = 'translateY(-10px)';

                    setTimeout(() => {
                        commentsPanel.style.display = 'none';
                    }, 300);
                }
            }
        }
    });
}

// Hashtag input enhancement
function setupHashtagInput() {
    const hashtagInputs = document.querySelectorAll('input[placeholder*="hashtag"], input[placeholder*="Hashtag"]');

    hashtagInputs.forEach(input => {
        input.addEventListener('keydown', function (e) {
            if (e.key === 'Enter' || e.key === ',') {
                e.preventDefault();

                const currentValue = this.value.trim();
                if (currentValue && !currentValue.endsWith('#')) {
                    this.value = currentValue + ' #';
                }
            }
        });

        input.addEventListener('input', function () {
            // Auto-format hashtags
            let value = this.value;
            const hashtags = value.match(/#\w+/g) || [];

            // Ensure hashtags start with #
            hashtags.forEach(tag => {
                if (!tag.startsWith('#')) {
                    value = value.replace(tag, '#' + tag);
                }
            });

            this.value = value;
        });
    });
}

// Hashtag click functionality
function setupHashtagClicks() {
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('hashtag') && e.target.classList.contains('clickable')) {
            const hashtag = e.target.getAttribute('data-hashtag');
            if (hashtag) {
                // Set the filter dropdown to the clicked hashtag
                const filterCategory = document.getElementById('FilterCategory');
                if (filterCategory) {
                    // Find the option with the matching value
                    for (let i = 0; i < filterCategory.options.length; i++) {
                        if (filterCategory.options[i].value.toLowerCase() === hashtag.toLowerCase()) {
                            filterCategory.selectedIndex = i;
                            break;
                        }
                    }
                    // Trigger the filter button
                    const filterBtn = document.getElementById('FilterButton');
                    if (filterBtn) {
                        filterBtn.click();
                    }
                }
            }
        }
    });
}

// Comment functionality
function setupCommentFunctionality() {
    // Comment submission
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('comment-submit')) {
            e.preventDefault();
            const postId = e.target.getAttribute('data-post-id');
            const commentInput = document.querySelector(`.comment-input[data-post-id="${postId}"]`);
            
            if (commentInput && commentInput.value.trim()) {
                addComment(postId, commentInput.value.trim());
                commentInput.value = '';
            }
        }
    });

    // Comment likes
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('comment-like-btn')) {
            e.preventDefault();
            const commentId = e.target.getAttribute('data-comment-id');
            toggleCommentLike(commentId, e.target);
        }
    });

    // Enter key support for comment submission
    document.addEventListener('keypress', function(e) {
        if (e.target.classList.contains('comment-input') && e.key === 'Enter') {
            e.preventDefault();
            const postId = e.target.getAttribute('data-post-id');
            const submitBtn = document.querySelector(`.comment-submit[data-post-id="${postId}"]`);
            if (submitBtn) {
                submitBtn.click();
            }
        }
    });
}

function addComment(postId, commentText) {
    const postItem = document.querySelector(`[data-post-id="${postId}"]`);
    if (!postItem) return;

    const commentsSection = postItem.querySelector('.comments-section');
    const commentForm = postItem.querySelector('.comment-form');
    
    // Create new comment element
    const newComment = document.createElement('div');
    newComment.className = 'comment-item';
    newComment.setAttribute('data-comment-id', Date.now()); // Use timestamp as temporary ID
    
    const currentTime = new Date();
    const timeAgo = formatTimeAgo(currentTime);
    
    newComment.innerHTML = `
        <div class="comment-header">
            <span class="comment-author">You</span>
            <span class="comment-date">Just now</span>
        </div>
        <div class="comment-text">${escapeHtml(commentText)}</div>
        <div class="comment-actions">
            <span class="comment-like-btn" data-comment-id="${Date.now()}">👍 0</span>
            <span class="comment-reply-btn">Reply</span>
        </div>
    `;
    
    // Insert comment before the comment form
    commentForm.parentNode.insertBefore(newComment, commentForm);
    
    // Update comment count
    updateCommentCount(postId);
    
    // Show success notification
    showNotification('Comment added successfully!', 'success');
}

function toggleCommentLike(commentId, likeBtn) {
    const isLiked = likeBtn.classList.contains('liked');
    const likeText = likeBtn.textContent;
    const currentLikes = parseInt(likeText.match(/\d+/)[0]);
    
    if (isLiked) {
        // Unlike
        likeBtn.classList.remove('liked');
        likeBtn.textContent = `👍 ${currentLikes - 1}`;
        showNotification('Comment unliked', 'info');
    } else {
        // Like
        likeBtn.classList.add('liked');
        likeBtn.textContent = `❤️ ${currentLikes + 1}`;
        showNotification('Comment liked!', 'success');
    }
}

function updateCommentCount(postId) {
    const postItem = document.querySelector(`[data-post-id="${postId}"]`);
    if (!postItem) return;
    
    const commentsSection = postItem.querySelector('.comments-section');
    const commentItems = commentsSection.querySelectorAll('.comment-item');
    const commentCount = commentItems.length;
    
    const commentBtn = postItem.querySelector('.comment-btn');
    if (commentBtn) {
        commentBtn.textContent = `💬 ${commentCount} Comment${commentCount !== 1 ? 's' : ''}`;
    }
}

function formatTimeAgo(date) {
    const now = new Date();
    const diffInSeconds = Math.floor((now - date) / 1000);
    
    if (diffInSeconds < 60) {
        return 'Just now';
    } else if (diffInSeconds < 3600) {
        const minutes = Math.floor(diffInSeconds / 60);
        return `${minutes}m ago`;
    } else if (diffInSeconds < 86400) {
        const hours = Math.floor(diffInSeconds / 3600);
        return `${hours}h ago`;
    } else {
        const days = Math.floor(diffInSeconds / 86400);
        return `${days}d ago`;
    }
}

function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// Utility functions
function formatDate(dateString) {
    const date = new Date(dateString);
    const now = new Date();
    const diffInSeconds = Math.floor((now - date) / 1000);

    if (diffInSeconds < 60) {
        return 'Just now';
    } else if (diffInSeconds < 3600) {
        const minutes = Math.floor(diffInSeconds / 60);
        return `${minutes}m ago`;
    } else if (diffInSeconds < 86400) {
        const hours = Math.floor(diffInSeconds / 3600);
        return `${hours}h ago`;
    } else if (diffInSeconds < 604800) {
        const days = Math.floor(diffInSeconds / 86400);
        return `${days}d ago`;
    } else {
        return date.toLocaleDateString();
    }
}

function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        padding: 12px 20px;
        border-radius: var(--border-radius);
        color: white;
        font-weight: 500;
        z-index: 1000;
        animation: slideIn 0.3s ease;
    `;

    // Set background color based on type
    switch (type) {
        case 'success':
            notification.style.backgroundColor = '#4caf50';
            break;
        case 'error':
            notification.style.backgroundColor = '#f44336';
            break;
        case 'warning':
            notification.style.backgroundColor = '#ff9800';
            break;
        default:
            notification.style.backgroundColor = '#2196f3';
    }

    document.body.appendChild(notification);

    // Remove notification after 3 seconds
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s ease';
        setTimeout(() => {
            if (notification.parentNode) {
                notification.parentNode.removeChild(notification);
            }
        }, 300);
    }, 3000);
}

// Add CSS animations
const style = document.createElement('style');
style.textContent = `
    @keyframes slideIn {
        from {
            transform: translateX(100%);
            opacity: 0;
        }
        to {
            transform: translateX(0);
            opacity: 1;
        }
    }
    
    @keyframes slideOut {
        from {
            transform: translateX(0);
            opacity: 1;
        }
        to {
            transform: translateX(100%);
            opacity: 0;
        }
    }
    
    .like-animation {
        animation: likePulse 0.3s ease;
    }
    
    @keyframes likePulse {
        0% { transform: scale(1); }
        50% { transform: scale(1.2); }
        100% { transform: scale(1); }
    }
    
    .image-preview {
        margin-top: 10px;
        padding: 10px;
        background: rgba(255, 255, 255, 0.1);
        border-radius: var(--border-radius);
        text-align: center;
    }
`;
document.head.appendChild(style);

// Initialize hashtag input when DOM is ready
document.addEventListener('DOMContentLoaded', function () {
    setupHashtagInput();
});

// Export functions for use in other scripts
window.ForumUtils = {
    showNotification,
    formatDate,
    validateImageFile
};