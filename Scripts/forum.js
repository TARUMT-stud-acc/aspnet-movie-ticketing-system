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

    // Image click-to-zoom
    setupImageZoom();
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
        searchInput.addEventListener('keypress', function (e) {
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
        searchBtn.addEventListener('click', function () {
            // let ASP.NET server handler run; just add quick UX feedback
            setTimeout(() => {
                this.innerHTML = 'Search';
                this.disabled = false;
            }, 0);
        });
    }
}

// Filter enhancement
function setupFilter() {
    const filterSort = document.getElementById('FilterSort');
    const filterBtn = document.getElementById('FilterButton');
    const clearFilterBtn = document.getElementById('ClearFilterButton');
    const searchInput = document.getElementById('SearchTextBox');

    // Add visual feedback for filter changes
    if (filterSort) {
        filterSort.addEventListener('change', function () {
            highlightActiveFilter();
        });
    }

    // Add loading state to filter button
    if (filterBtn) {
        filterBtn.addEventListener('click', function () {
            // allow server postback to handle filter
            setTimeout(() => {
                this.innerHTML = 'Apply Filter';
                this.disabled = false;
            }, 0);
        });
    }

    // Add confirmation for clear filter
    if (clearFilterBtn) {
        clearFilterBtn.addEventListener('click', function (e) {
            const hasActiveFilter = (filterSort && filterSort.selectedIndex > 0) ||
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
            // Let ASP.NET server postback handle toggling; avoid client-side DOM toggles that fight server rendering
            return;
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
    document.addEventListener('click', function (e) {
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
    document.addEventListener('click', function (e) {
        if (e.target.classList.contains('comment-submit')) {
            // If markup provides server CommandName, let ASP.NET handle it.
            // Only prevent default if using pure client-side attributes.
            const hasDataPostId = e.target.hasAttribute('data-post-id');
            if (hasDataPostId) {
                e.preventDefault();
                const postId = e.target.getAttribute('data-post-id');
                const commentInput = document.querySelector(`.comment-input[data-post-id="${postId}"]`);
                if (commentInput) {
                    const val = (commentInput.value || '').trim();
                    if (val.length < 1) { alert('Comment cannot be empty.'); return; }
                    if (val.length > 1000) { alert('Comment is too long (max 1000 characters).'); return; }
                    addComment(postId, val);
                    commentInput.value = '';
                }
            }
        }
    });

    // Comment likes
    document.addEventListener('click', function (e) {
        if (e.target.classList.contains('comment-like-btn')) {
            e.preventDefault();
            const commentId = e.target.getAttribute('data-comment-id');
            if (!/^\d+$/.test(String(commentId || ''))) { return; }
            toggleCommentLike(commentId, e.target);
        }
    });

    // Enter key support for comment submission
    document.addEventListener('keypress', function (e) {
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

function setupImageZoom(){
    document.addEventListener('click', function(e){
        if (e.target && e.target.classList && e.target.classList.contains('post-image')){
            const src = e.target.getAttribute('src');
            if(!src) return;
            const backdrop = document.createElement('div');
            backdrop.className = 'image-modal-backdrop';
            const img = document.createElement('img');
            img.src = src;
            backdrop.appendChild(img);
            backdrop.addEventListener('click', function(){
                if (backdrop.parentNode) backdrop.parentNode.removeChild(backdrop);
            });
            document.body.appendChild(backdrop);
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
        color: var(--text-color);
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
            notification.style.backgroundColor = 'var(--primary-red)';
            break;
        case 'warning':
            notification.style.backgroundColor = 'var(--primary-red)';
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

// Reply form toggle functionality
function toggleReplyForm(replyButton) {
    // Find the comment item that contains this reply button
    const commentItem = replyButton.closest('.comment-item');
    if (!commentItem) return false;
    
    // Find the reply form panel within this comment
    const replyFormPanel = commentItem.querySelector('.reply-form');
    if (!replyFormPanel) return false;
    
    // Hide all other reply forms first
    const allReplyForms = document.querySelectorAll('.reply-form');
    allReplyForms.forEach(form => {
        if (form !== replyFormPanel) {
            form.style.display = 'none';
        }
    });
    
    // Toggle the current reply form
    if (replyFormPanel.style.display === 'none' || replyFormPanel.style.display === '') {
        replyFormPanel.style.display = 'flex';
        // Focus the textbox
        const textbox = replyFormPanel.querySelector('.comment-input');
        if (textbox) {
            setTimeout(() => textbox.focus(), 100);
        }
    } else {
        replyFormPanel.style.display = 'none';
    }
    
    // Prevent the postback
    return false;
}

// Reply submission functionality
function submitReply(submitButton) {
    // Find the reply form panel
    const replyFormPanel = submitButton.closest('.reply-form');
    if (!replyFormPanel) return false;
    
    // Get the textbox and comment ID
    const textbox = replyFormPanel.querySelector('.comment-input');
    const commentId = submitButton.getAttribute('CommandArgument') || submitButton.getAttribute('data-comment-id');
    
    if (!textbox || !commentId) return false;
    
    const replyText = textbox.value.trim();
    if (!replyText) {
        alert('Please enter a reply.');
        textbox.focus();
        return false;
    }
    
    // Show loading state
    const originalText = submitButton.textContent;
    submitButton.textContent = 'Submitting...';
    submitButton.disabled = true;
    
    // Submit via AJAX
    const formData = new FormData();
    formData.append('commentId', commentId);
    formData.append('replyText', replyText);
    
    fetch(window.location.href, {
        method: 'POST',
        body: formData,
        headers: {
            'X-Requested-With': 'XMLHttpRequest'
        }
    })
    .then(response => response.text())
    .then(data => {
        // Clear the form and hide it
        textbox.value = '';
        replyFormPanel.style.display = 'none';
        
        // Show success message
        showNotification('Reply submitted successfully!', 'success');
        
        // Refresh the page to show the new reply
        setTimeout(() => {
            window.location.reload();
        }, 1000);
    })
    .catch(error => {
        console.error('Error submitting reply:', error);
        showNotification('Error submitting reply. Please try again.', 'error');
        
        // Restore button state
        submitButton.textContent = originalText;
        submitButton.disabled = false;
    });
    
    // Prevent the default postback
    return false;
}

// Export functions for use in other scripts
window.ForumUtils = {
    showNotification,
    formatDate,
    validateImageFile,
    toggleReplyForm
};