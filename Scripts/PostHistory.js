// Post History JavaScript Enhancements
// This file provides client-side functionality for the post history page

document.addEventListener('DOMContentLoaded', function () {
    // Initialize post history functionality
    initializePostHistory();
});

// Functions called from server-side code
function updateStats(totalPosts, totalLikes, totalComments, activePosts) {
    const totalPostsEl = document.getElementById('totalPosts');
    const totalLikesEl = document.getElementById('totalLikes');
    const totalCommentsEl = document.getElementById('totalComments');
    const activePostsEl = document.getElementById('activePosts');

    if (totalPostsEl) totalPostsEl.textContent = totalPosts;
    if (totalLikesEl) totalLikesEl.textContent = totalLikes;
    if (totalCommentsEl) totalCommentsEl.textContent = totalComments;
    if (activePostsEl) activePostsEl.textContent = activePosts;
}

function loadPostsFromServer(postsHtml) {
    const postsContainer = document.getElementById('postsContainer');
    if (postsContainer) {
        postsContainer.innerHTML = postsHtml;
        
        // Re-initialize event listeners for dynamically loaded posts
        setupEditPost();
        setupDeletePost();
    }
}

function showNoPostsMessage() {
    const noPostsMessage = document.getElementById('noPostsMessage');
    const postsContainer = document.getElementById('postsContainer');
    
    if (noPostsMessage) {
        noPostsMessage.style.display = 'block';
    }
    if (postsContainer) {
        postsContainer.innerHTML = '';
    }
}

function initializePostHistory() {
    // Search and filter functionality
    setupSearchAndFilter();

    // Edit post functionality
    setupEditPost();

    // Delete post functionality
    setupDeletePost();

    // View toggle functionality
    setupViewToggle();

    // Modal functionality
    setupModals();
    
    // Image preview functionality
    setupImagePreview();
}

// Search and filter functionality
function setupSearchAndFilter() {
    const searchInput = document.getElementById('SearchTextBox');
    const searchBtn = document.getElementById('SearchButton');
    const filterStatus = document.getElementById('FilterStatus');
    const filterSort = document.getElementById('FilterSort');
    const filterBtn = document.getElementById('FilterButton');
    const clearFilterBtn = document.getElementById('ClearFilterButton');

    // Search functionality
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

    // Add loading state to filter button
    if (filterBtn) {
        filterBtn.addEventListener('click', function() {
            this.innerHTML = '<span class="loading-spinner"></span> Applying...';
            this.disabled = true;
            
            // Re-enable after a short delay
            setTimeout(() => {
                this.innerHTML = 'Apply Filter';
                this.disabled = false;
            }, 1000);
        });
    }

    // Add confirmation for clear filter
    if (clearFilterBtn) {
        clearFilterBtn.addEventListener('click', function(e) {
            const hasActiveFilter = (filterStatus && filterStatus.selectedIndex > 0) || 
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
}

// Edit post functionality
function setupEditPost() {
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('edit-btn')) {
            e.preventDefault();
            const postId = e.target.getAttribute('data-post-id');
            openEditModal(postId);
        }
    });
}

function openEditModal(postId) {
    const postCard = document.querySelector(`[data-post-id="${postId}"]`);
    if (!postCard) return;

    // Get post data
    const title = postCard.querySelector('h4').textContent;
    const content = postCard.querySelector('p').textContent;
    const hashtags = Array.from(postCard.querySelectorAll('.hashtag'))
        .map(tag => tag.textContent.replace('#', ''))
        .join(' ');
    const status = postCard.getAttribute('data-status');

    // Get image data if available
    const imageElement = postCard.querySelector('.post-image img');
    const currentImageSrc = imageElement ? imageElement.src : '';
    const currentImageAlt = imageElement ? imageElement.alt : '';

    // Populate modal
    document.getElementById('editTitle').value = title;
    document.getElementById('editContent').value = content;
    document.getElementById('editHashtags').value = hashtags;
    document.getElementById('editStatus').value = status;

    // Handle current image display
    const currentImageEl = document.getElementById('editCurrentImage');
    const noImageEl = document.getElementById('editNoImage');
    
    if (currentImageSrc && currentImageSrc !== '') {
        currentImageEl.src = currentImageSrc;
        currentImageEl.alt = currentImageAlt;
        currentImageEl.style.display = 'block';
        noImageEl.style.display = 'none';
    } else {
        currentImageEl.style.display = 'none';
        noImageEl.style.display = 'block';
    }

    // Clear file input
    document.getElementById('editImageUpload').value = '';

    // Store post ID for save operation
    document.getElementById('editModal').setAttribute('data-edit-post-id', postId);

    // Show modal
    document.getElementById('editModal').style.display = 'block';
}

// Delete post functionality
function setupDeletePost() {
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('delete-btn')) {
            e.preventDefault();
            const postId = e.target.getAttribute('data-post-id');
            openDeleteModal(postId);
        }
    });
}

function openDeleteModal(postId) {
    const postCard = document.querySelector(`[data-post-id="${postId}"]`);
    if (!postCard) return;

    // Get post data
    const title = postCard.querySelector('h4').textContent;
    const content = postCard.querySelector('p').textContent;

    // Populate modal
    document.getElementById('deletePostTitle').textContent = title;
    document.getElementById('deletePostContent').textContent = content;

    // Store post ID for delete operation
    document.getElementById('deleteModal').setAttribute('data-delete-post-id', postId);

    // Show modal
    document.getElementById('deleteModal').style.display = 'block';
}

// View toggle functionality
function setupViewToggle() {
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('view-btn')) {
            e.preventDefault();
            const view = e.target.getAttribute('data-view');
            toggleView(view);
        }
    });
}

function toggleView(view) {
    const postsContainer = document.getElementById('postsContainer');
    const viewBtns = document.querySelectorAll('.view-btn');

    // Update active button
    viewBtns.forEach(btn => {
        btn.classList.remove('active');
        if (btn.getAttribute('data-view') === view) {
            btn.classList.add('active');
        }
    });

    // Update container class
    if (view === 'list') {
        postsContainer.classList.add('posts-list');
        postsContainer.classList.remove('posts-grid');
    } else {
        postsContainer.classList.add('posts-grid');
        postsContainer.classList.remove('posts-list');
    }
}

// Modal functionality
function setupModals() {
    // Edit modal
    const editModal = document.getElementById('editModal');
    const closeEditModal = document.getElementById('closeEditModal');
    const cancelEdit = document.getElementById('cancelEdit');
    const saveEdit = document.getElementById('saveEdit');

    // Close edit modal
    if (closeEditModal) {
        closeEditModal.addEventListener('click', () => {
            editModal.style.display = 'none';
        });
    }

    if (cancelEdit) {
        cancelEdit.addEventListener('click', () => {
            editModal.style.display = 'none';
        });
    }

    // Save edit
    if (saveEdit) {
        saveEdit.addEventListener('click', () => {
            savePostEdit();
        });
    }

    // Delete modal
    const deleteModal = document.getElementById('deleteModal');
    const closeDeleteModal = document.getElementById('closeDeleteModal');
    const cancelDelete = document.getElementById('cancelDelete');
    const confirmDelete = document.getElementById('confirmDelete');

    // Close delete modal
    if (closeDeleteModal) {
        closeDeleteModal.addEventListener('click', () => {
            deleteModal.style.display = 'none';
        });
    }

    if (cancelDelete) {
        cancelDelete.addEventListener('click', () => {
            deleteModal.style.display = 'none';
        });
    }

    // Confirm delete
    if (confirmDelete) {
        confirmDelete.addEventListener('click', () => {
            deletePost();
        });
    }

    // Close modals when clicking outside
    window.addEventListener('click', function(e) {
        if (e.target === editModal) {
            editModal.style.display = 'none';
        }
        if (e.target === deleteModal) {
            deleteModal.style.display = 'none';
        }
    });
}

function savePostEdit() {
    const postId = document.getElementById('editModal').getAttribute('data-edit-post-id');
    const title = document.getElementById('editTitle').value.trim();
    const content = document.getElementById('editContent').value.trim();
    const hashtags = document.getElementById('editHashtags').value.trim();
    const status = document.getElementById('editStatus').value;

    // Validation
    if (!title || !content) {
        showNotification('Please fill in all required fields.', 'error');
        return;
    }

    // Show loading state
    const saveBtn = document.getElementById('saveEdit');
    const originalText = saveBtn.textContent;
    saveBtn.textContent = 'Saving...';
    saveBtn.disabled = true;

    // Call web method to update post
    PageMethods.UpdatePost(postId, title, content, hashtags, status, onUpdateSuccess, onUpdateError);

    function onUpdateSuccess(result) {
        try {
            const response = JSON.parse(result);
            if (response.success) {
                // Update post card
                const postCard = document.querySelector(`[data-post-id="${postId}"]`);
                if (postCard) {
                    postCard.querySelector('h4').textContent = title;
                    postCard.querySelector('p').textContent = content;
                    postCard.setAttribute('data-status', status);

                    // Update hashtags
                    const hashtagsContainer = postCard.querySelector('.post-hashtags');
                    hashtagsContainer.innerHTML = '';
                    hashtags.split(' ').forEach(tag => {
                        if (tag.trim()) {
                            const hashtagSpan = document.createElement('span');
                            hashtagSpan.className = 'hashtag';
                            hashtagSpan.textContent = `#${tag.trim()}`;
                            hashtagsContainer.appendChild(hashtagSpan);
                        }
                    });

                    // Update status badge
                    const statusBadge = postCard.querySelector('.post-status');
                    statusBadge.textContent = status.charAt(0).toUpperCase() + status.slice(1);
                    statusBadge.className = `post-status ${status}`;
                }

                // Close modal
                document.getElementById('editModal').style.display = 'none';

                // Show success notification
                showNotification('Post updated successfully!', 'success');
            } else {
                showNotification(response.message || 'Error updating post', 'error');
            }
        } catch (e) {
            showNotification('Error parsing server response', 'error');
        }
        
        // Reset button
        saveBtn.textContent = originalText;
        saveBtn.disabled = false;
    }

    function onUpdateError(error) {
        showNotification('Error updating post: ' + error.get_message(), 'error');
        saveBtn.textContent = originalText;
        saveBtn.disabled = false;
    }
}

function createImageContainer(postCard) {
    const imageContainer = document.createElement('div');
    imageContainer.className = 'post-image';
    const contentDiv = postCard.querySelector('.post-content');
    contentDiv.insertBefore(imageContainer, contentDiv.querySelector('.post-hashtags'));
    return imageContainer;
}

// Image preview functionality
function setupImagePreview() {
    const imageUpload = document.getElementById('editImageUpload');
    if (imageUpload) {
        imageUpload.addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    // Create or update preview
                    let preview = document.getElementById('imagePreview');
                    if (!preview) {
                        preview = document.createElement('div');
                        preview.id = 'imagePreview';
                        preview.className = 'image-preview';
                        imageUpload.parentNode.appendChild(preview);
                    }
                    
                    preview.innerHTML = `
                        <h4>Preview:</h4>
                        <img src="${e.target.result}" alt="Preview" />
                    `;
                };
                reader.readAsDataURL(file);
            }
        });
    }
}

function deletePost() {
    const postId = document.getElementById('deleteModal').getAttribute('data-delete-post-id');
    const postCard = document.querySelector(`[data-post-id="${postId}"]`);

    // Show loading state
    const deleteBtn = document.getElementById('confirmDelete');
    const originalText = deleteBtn.textContent;
    deleteBtn.textContent = 'Deleting...';
    deleteBtn.disabled = true;

    // Call web method to delete post
    PageMethods.DeletePost(postId, onDeleteSuccess, onDeleteError);

    function onDeleteSuccess(result) {
        try {
            const response = JSON.parse(result);
            if (response.success) {
                if (postCard) {
                    // Add fade out animation
                    postCard.style.transition = 'all 0.3s ease';
                    postCard.style.opacity = '0';
                    postCard.style.transform = 'scale(0.8)';

                    setTimeout(() => {
                        postCard.remove();
                        
                        // Check if no posts remain
                        const remainingPosts = document.querySelectorAll('.post-card');
                        if (remainingPosts.length === 0) {
                            document.getElementById('noPostsMessage').style.display = 'block';
                        }
                    }, 300);
                }

                // Close modal
                document.getElementById('deleteModal').style.display = 'none';

                // Show success notification
                showNotification('Post deleted successfully!', 'success');
            } else {
                showNotification(response.message || 'Error deleting post', 'error');
            }
        } catch (e) {
            showNotification('Error parsing server response', 'error');
        }
        
        // Reset button
        deleteBtn.textContent = originalText;
        deleteBtn.disabled = false;
    }

    function onDeleteError(error) {
        showNotification('Error deleting post: ' + error.get_message(), 'error');
        deleteBtn.textContent = originalText;
        deleteBtn.disabled = false;
    }
}

// Utility functions
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 50px;
        right: 20px;
        padding: 12px 20px;
        border-radius: 6px;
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
    
    .loading-spinner {
        display: inline-block;
        width: 16px;
        height: 16px;
        border: 2px solid rgba(255, 255, 255, 0.3);
        border-radius: 50%;
        border-top-color: white;
        animation: spin 1s ease-in-out infinite;
        margin-right: 8px;
    }
    
    @keyframes spin {
        to { transform: rotate(360deg); }
    }
    
    .posts-list {
        display: flex;
        flex-direction: column;
        gap: 15px;
    }
    
    .posts-list .post-card {
        display: flex;
        align-items: center;
        gap: 20px;
    }
    
    .posts-list .post-content {
        flex: 1;
    }
    
    .posts-list .post-stats {
        flex-shrink: 0;
    }
`;
document.head.appendChild(style); 