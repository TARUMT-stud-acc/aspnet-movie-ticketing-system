// Post History JavaScript Enhancements
// This file provides client-side functionality for the post history page

console.log('PostHistory.js loaded successfully');

document.addEventListener('DOMContentLoaded', function () {
    console.log('DOM Content Loaded - initializing PostHistory');
    // Initialize post history functionality
    initializePostHistory();
    // Default to list view
    toggleView('list');

    // Simple lightbox overlay for enlarging images
    // Create once after DOM ready
    let overlay = document.querySelector('.image-lightbox-overlay');
    if (!overlay) {
        overlay = document.createElement('div');
        overlay.className = 'image-lightbox-overlay';
        const img = document.createElement('img');
        overlay.appendChild(img);
        overlay.addEventListener('click', () => { overlay.style.display = 'none'; });
        document.body.appendChild(overlay);
    }

    document.addEventListener('click', function(e) {
        const img = e.target.closest('img.post-image-display, .post-image-container img, .post-image img, #PostImageBound');
        if (img) {
            const big = overlay.querySelector('img');
            const galleryRoot = img.closest('.post-image-gallery');
            const galleryImages = galleryRoot ? Array.from(galleryRoot.querySelectorAll('img')) : [img];
            const sources = galleryImages.map(i => i.getAttribute('src') || i.src).filter(Boolean);
            let index = Math.max(0, galleryImages.indexOf(img));
            const update = () => { big.src = sources[index]; };
            update();
            overlay.style.display = 'flex';
            // Keyboard navigation
            const keyHandler = (ev) => {
                if (ev.key === 'ArrowRight') { index = (index + 1) % sources.length; update(); }
                else if (ev.key === 'ArrowLeft') { index = (index - 1 + sources.length) % sources.length; update(); }
                else if (ev.key === 'Escape') { overlay.style.display = 'none'; document.removeEventListener('keydown', keyHandler); }
            };
            document.addEventListener('keydown', keyHandler);
            overlay.addEventListener('click', () => { overlay.style.display = 'none'; document.removeEventListener('keydown', keyHandler); }, { once: true });
        }
    });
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

    // Prefer data attribute if present, fallback to finding img elements
    const imageElement = postCard.querySelector('.post-image-container img, .post-image img, img.post-image-display, img[id$="PostImageBound"]');
    let currentImageSrc = postCard.getAttribute('data-image') || '';
    if (!currentImageSrc && imageElement) {
        currentImageSrc = imageElement.getAttribute('src') || imageElement.src || '';
    }
    const currentImageAlt = imageElement ? (imageElement.alt || 'Post image') : 'Post image';

    // Populate modal
    document.getElementById('editTitle').value = title;
    document.getElementById('editContent').value = content;
    document.getElementById('editHashtags').value = hashtags;
    // Status control removed from modal

    // Handle current image display
    // Current image section removed from modal; gallery below will handle display/deletion

    // Clear file input
    document.getElementById('editImageUpload').value = '';

    // Store post ID for save operation
    document.getElementById('editModal').setAttribute('data-edit-post-id', postId);

    // Populate full image gallery with delete toggles
    const galleryEl = document.getElementById('editImageGallery');
    if (galleryEl) {
        galleryEl.innerHTML = '';
        const galleryRoot = postCard.querySelector('.post-image-gallery');
        const imgs = galleryRoot ? Array.from(galleryRoot.querySelectorAll('img')) : (imageElement ? [imageElement] : []);
        imgs.forEach((im) => {
            const wrap = document.createElement('div');
            wrap.className = 'thumb-wrap';
            const thumb = document.createElement('img');
            thumb.src = im.getAttribute('src') || im.src;
            thumb.className = 'post-image-display';
            const del = document.createElement('button');
            del.type = 'button';
            del.className = 'thumb-delete';
            del.textContent = '×';
            del.addEventListener('click', function() {
                // toggle deletion mark
                const toDelete = this.getAttribute('data-delete') === 'true' ? 'false' : 'true';
                this.setAttribute('data-delete', toDelete);
                wrap.style.opacity = toDelete === 'true' ? '0.5' : '1';
            });
            wrap.appendChild(thumb);
            wrap.appendChild(del);
            galleryEl.appendChild(wrap);
        });
    }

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
        if (e.target.closest && e.target.closest('a.comment-toggle')) {
            e.preventDefault();
            const a = e.target.closest('a.comment-toggle');
            const postId = a.getAttribute('data-post-id');
            const panel = document.getElementById('comments-' + postId);
            if (panel) {
                panel.style.display = panel.style.display === 'none' || panel.style.display === '' ? 'block' : 'none';
            }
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
    console.log('=== SAVE BUTTON CLICKED (External JS) ===');
    alert('Save button clicked! Check console for details.');
    
    const postId = document.getElementById('editModal').getAttribute('data-edit-post-id');
    const title = (document.getElementById('editTitle').value || '').trim();
    const content = (document.getElementById('editContent').value || '').trim();
    const hashtags = (document.getElementById('editHashtags').value || '').trim();
    // Status control removed from modal; keep sending existing data-status if needed later
    const status = postId ? (document.querySelector(`[data-post-id="${postId}"]`)?.getAttribute('data-status') || 'published') : 'published';
    const removeImage = 'false';

    console.log('Saving post edit:', { postId, title, content, hashtags, status });

    // Validation
    if (!title || title.length < 3) { showNotification('Title must be at least 3 characters.', 'error'); return; }
    if (!content || content.length < 10) { showNotification('Content must be at least 10 characters.', 'error'); return; }
    if (title.length > 200) { showNotification('Title is too long (max 200).', 'error'); return; }
    if (content.length > 5000) { showNotification('Content is too long (max 5000).', 'error'); return; }
    if (hashtags.length > 200) { showNotification('Hashtags too long (max 200).', 'error'); return; }

    // Collect fields to submit through the existing ASP.NET form
    // Collect deletion list from gallery
    let deleteList = [];
    const galleryEl = document.getElementById('editImageGallery');
    if (galleryEl) {
        const thumbs = Array.from(galleryEl.querySelectorAll('.thumb-wrap'));
        thumbs.forEach(w => {
            const del = w.querySelector('.thumb-delete');
            if (del && del.getAttribute('data-delete') === 'true') {
                const img = w.querySelector('img');
                if (img) deleteList.push(img.getAttribute('src') || img.src);
            }
        });
    }

    // Also check the simple image gallery for deleted images
    const simpleGalleryEl = document.getElementById('editImageGallery');
    if (simpleGalleryEl) {
        const deleteImagesField = document.getElementById('deleteImages');
        if (deleteImagesField && deleteImagesField.value) {
            const simpleDeleteList = deleteImagesField.value.split('|').filter(img => img.trim() !== '');
            deleteList = deleteList.concat(simpleDeleteList);
            console.log('Simple gallery delete list:', simpleDeleteList);
        }
    }

    console.log('Final delete list:', deleteList);
    console.log('DeleteImages field value:', document.getElementById('deleteImages')?.value);

    const fields = {
        'editPostId': postId,
        'editTitle': title,
        'editContent': content,
        'editHashtags': hashtags,
        'editStatus': status,
        'removeImage': removeImage,
        'deleteImages': deleteList.join('|')
    };
    
    console.log('Form fields being submitted:', fields);
    submitThroughAspNetForm(fields);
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
    console.log('Deleting post:', postId);
    submitThroughAspNetForm({ deletePostId: postId });
}

// Submit helper that posts via the existing ASP.NET WebForms form so ViewState/EventValidation are included
function submitThroughAspNetForm(fields) {
    console.log('=== SUBMITTING FORM ===');
    console.log('Fields to submit:', fields);
    
    const aspForm = document.querySelector('form');
    if (!aspForm) {
        console.error('Cannot find ASP.NET form to submit');
        return;
    }
    
    console.log('Found ASP.NET form:', aspForm);
    
    // Remove any previous temp inputs
    aspForm.querySelectorAll('input[data-temp-field="true"]').forEach(el => el.remove());
    
    // Append hidden inputs
    Object.entries(fields).forEach(([name, value]) => {
        const input = document.createElement('input');
        input.type = 'hidden';
        input.name = name;
        input.value = value;
        input.setAttribute('data-temp-field', 'true');
        aspForm.appendChild(input);
        console.log('Added field:', name, '=', value);
    });
    
    // Ensure file uploads (multiple) are posted
    const fileInput = document.getElementById('editImageUpload');
    if (fileInput && fileInput.files && fileInput.files.length > 0) {
        fileInput.setAttribute('name', 'editImageUpload');
        if (!aspForm.contains(fileInput)) {
            aspForm.appendChild(fileInput);
        }
        aspForm.enctype = 'multipart/form-data';
        aspForm.method = 'POST';
    }
    
    console.log('Submitting form...');
    // Submit
    aspForm.submit();
}

// Test functions - Make sure they're globally accessible
window.testEditOperation = function() {
    console.log('testEditOperation called - Testing edit operation...');
    // Find first post card
    const firstPost = document.querySelector('.post-card');
    if (firstPost) {
        const postId = firstPost.getAttribute('data-post-id');
        console.log('Found post ID:', postId);
        
        // Simulate edit form submission
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = window.location.href;
        
        const fields = {
            'editPostId': postId,
            'editTitle': 'Test Title Updated',
            'editContent': 'Test content updated for testing',
            'editHashtags': 'test updated',
            'editStatus': 'published'
        };
        
        for (const [name, value] of Object.entries(fields)) {
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = name;
            input.value = value;
            form.appendChild(input);
        }
        
        document.body.appendChild(form);
        form.submit();
    } else {
        console.log('No posts found to test with');
    }
};

window.testDeleteOperation = function() {
    console.log('testDeleteOperation called - Testing delete operation...');
    // Find first post card
    const firstPost = document.querySelector('.post-card');
    if (firstPost) {
        const postId = firstPost.getAttribute('data-post-id');
        console.log('Found post ID for deletion:', postId);
        
        // Simulate delete form submission
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = window.location.href;
        
        const input = document.createElement('input');
        input.type = 'hidden';
        input.name = 'deletePostId';
        input.value = postId;
        form.appendChild(input);
        
        document.body.appendChild(form);
        form.submit();
    } else {
        console.log('No posts found to test with');
    }
};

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
