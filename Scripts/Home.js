// Home.js - Scroll Animation Handler + Movie Slider
document.addEventListener('DOMContentLoaded', function () {
    // Initialize scroll animations
    initScrollAnimations();

    // Add smooth scrolling for internal links
    initSmoothScrolling();

    // Add enhanced hover effects
    initEnhancedHoverEffects();

    // Initialize movie slider
    initMovieSlider();
});

function initMovieSlider() {
    // Movie Slider JavaScript
    var $ = function (selector, context) {
        var context = context || document;
        var elements = context.querySelectorAll(selector);
        return [].slice.call(elements);
    };

    function _fncSliderInit($slider, options) {
        var prefix = ".fnc-";
        var $slider = $slider;
        var $slidesCont = $slider.querySelector(prefix + "slider__slides");
        var $slides = $(prefix + "slide", $slider);
        var $controls = $(prefix + "nav__control", $slider);
        var $controlsBgs = $(prefix + "nav__bg", $slider);
        var $progressAS = $(prefix + "nav__control-progress", $slider);

        var numOfSlides = $slides.length;
        var curSlide = 1;
        var sliding = false;
        var slidingAT = +parseFloat(getComputedStyle($slidesCont)["transition-duration"]) * 1000;
        var slidingDelay = +parseFloat(getComputedStyle($slidesCont)["transition-delay"]) * 1000;

        var autoSlidingActive = false;
        var autoSlidingTO;
        var autoSlidingDelay = 5000;
        var autoSlidingBlocked = false;

        var $activeSlide;
        var $activeControlsBg;
        var $prevControl;

        function setIDs() {
            $slides.forEach(function ($slide, index) {
                $slide.classList.add("fnc-slide-" + (index + 1));
            });

            $controls.forEach(function ($control, index) {
                $control.setAttribute("data-slide", index + 1);
                $control.classList.add("fnc-nav__control-" + (index + 1));
            });

            $controlsBgs.forEach(function ($bg, index) {
                $bg.classList.add("fnc-nav__bg-" + (index + 1));
            });
        }

        setIDs();

        function afterSlidingHandler() {
            var prevSlide = $slider.querySelector(".m--previous-slide");
            var prevNavBg = $slider.querySelector(".m--previous-nav-bg");

            if (prevSlide) {
                prevSlide.classList.remove("m--active-slide", "m--previous-slide");
            }
            if (prevNavBg) {
                prevNavBg.classList.remove("m--active-nav-bg", "m--previous-nav-bg");
            }

            $activeSlide.classList.remove("m--before-sliding");
            $activeControlsBg.classList.remove("m--nav-bg-before");
            $prevControl.classList.remove("m--prev-control");
            $prevControl.classList.add("m--reset-progress");
            var triggerLayout = $prevControl.offsetTop;
            $prevControl.classList.remove("m--reset-progress");

            sliding = false;

            if (autoSlidingActive && !autoSlidingBlocked) {
                setAutoslidingTO();
            }
        }

        function performSliding(slideID) {
            if (sliding) return;
            sliding = true;
            window.clearTimeout(autoSlidingTO);
            curSlide = slideID;

            $prevControl = $slider.querySelector(".m--active-control");
            if ($prevControl) {
                $prevControl.classList.remove("m--active-control");
                $prevControl.classList.add("m--prev-control");
            }

            var newControl = $slider.querySelector(prefix + "nav__control-" + slideID);
            if (newControl) {
                newControl.classList.add("m--active-control");
            }

            $activeSlide = $slider.querySelector(prefix + "slide-" + slideID);
            $activeControlsBg = $slider.querySelector(prefix + "nav__bg-" + slideID);

            var currentActiveSlide = $slider.querySelector(".m--active-slide");
            var currentActiveNavBg = $slider.querySelector(".m--active-nav-bg");

            if (currentActiveSlide) {
                currentActiveSlide.classList.add("m--previous-slide");
            }
            if (currentActiveNavBg) {
                currentActiveNavBg.classList.add("m--previous-nav-bg");
            }

            $activeSlide.classList.add("m--before-sliding");
            $activeControlsBg.classList.add("m--nav-bg-before");

            var layoutTrigger = $activeSlide.offsetTop;

            $activeSlide.classList.add("m--active-slide");
            $activeControlsBg.classList.add("m--active-nav-bg");

            setTimeout(afterSlidingHandler, slidingAT + slidingDelay);
        }

        function controlClickHandler() {
            if (sliding) return;
            if (this.classList.contains("m--active-control")) return;

            if (options.blockASafterClick) {
                autoSlidingBlocked = true;
                $slider.classList.add("m--autosliding-blocked");
            }

            var slideID = +this.getAttribute("data-slide");
            performSliding(slideID);
        }

        $controls.forEach(function ($control) {
            $control.addEventListener("click", controlClickHandler);
        });

        // Handle Book Now button clicks
        var bookNowButtons = document.querySelectorAll('.fnc-slide__action-btn');
        bookNowButtons.forEach(function (button) {
            button.addEventListener('click', function () {
                window.location.href = 'MovieList.aspx';
            });
        });

        function setAutoslidingTO() {
            window.clearTimeout(autoSlidingTO);
            var delay = +options.autoSlidingDelay || autoSlidingDelay;
            curSlide++;
            if (curSlide > numOfSlides) curSlide = 1;

            autoSlidingTO = setTimeout(function () {
                performSliding(curSlide);
            }, delay);
        }

        if (options.autoSliding || +options.autoSlidingDelay > 0) {
            if (options.autoSliding === false) return;

            autoSlidingActive = true;
            setAutoslidingTO();

            $slider.classList.add("m--with-autosliding");
            var triggerLayout = $slider.offsetTop;

            var delay = +options.autoSlidingDelay || autoSlidingDelay;
            delay += slidingDelay + slidingAT;

            $progressAS.forEach(function ($progress) {
                $progress.style.transition = "transform " + (delay / 1000) + "s";
            });
        }

        var firstControl = $slider.querySelector(".fnc-nav__control:first-child");
        if (firstControl) {
            firstControl.classList.add("m--active-control");
        }
    }

    var fncSlider = function (sliderSelector, options) {
        var $sliders = $(sliderSelector);
        $sliders.forEach(function ($slider) {
            _fncSliderInit($slider, options);
        });
    };

    // Initialize the slider
    fncSlider(".cinema-slider", { autoSlidingDelay: 4000 });
}

function initScrollAnimations() {
    // Create intersection observer for fade animations
    const observerOptions = {
        threshold: 0.1,
        rootMargin: '0px 0px -50px 0px'
    };

    const observer = new IntersectionObserver(function (entries) {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add('visible');
            }
        });
    }, observerOptions);

    // Add animation classes to elements and observe them
    addAnimationClasses();

    // Observe all elements with fade-in classes
    const animatedElements = document.querySelectorAll([
        '.fade-in',
        '.fade-in-left',
        '.fade-in-right',
        '.fade-in-scale'
    ].join(', '));

    animatedElements.forEach(element => {
        observer.observe(element);
    });
}

function addAnimationClasses() {
    // Hero section animations
    const heroContent = document.querySelector('.hero-content');
    const heroImage = document.querySelector('.hero-image');

    if (heroContent) {
        heroContent.classList.add('fade-in-left');
    }
    if (heroImage) {
        heroImage.classList.add('fade-in-right');
    }

    // Section headers
    const sectionHeaders = document.querySelectorAll('.section-header');
    sectionHeaders.forEach(header => {
        header.classList.add('fade-in');
    });

    // Movie cards with staggered animation
    const movieCards = document.querySelectorAll('.movie-card');
    movieCards.forEach((card, index) => {
        card.classList.add('fade-in-scale');
        if (index < 6) {
            card.classList.add(`delay-${index + 1}`);
        }
    });

    // Upcoming cards
    const upcomingCards = document.querySelectorAll('.upcoming-card');
    upcomingCards.forEach((card, index) => {
        card.classList.add('fade-in');
        if (index < 4) {
            card.classList.add(`delay-${index + 1}`);
        }
    });

    // Community cards
    const communityCards = document.querySelectorAll('.community-card');
    communityCards.forEach((card, index) => {
        card.classList.add('fade-in-scale');
        card.classList.add(`delay-${index + 1}`);
    });

    // Stats cards
    const statCards = document.querySelectorAll('.stat-card');
    statCards.forEach((card, index) => {
        card.classList.add('fade-in');
        card.classList.add(`delay-${index + 1}`);
    });

    // Alternating left-right animation for larger sections
    const sections = document.querySelectorAll('.section-wrapper');
    sections.forEach((section, index) => {
        if (index % 2 === 0) {
            section.classList.add('fade-in-left');
        } else {
            section.classList.add('fade-in-right');
        }
    });
}

function initSmoothScrolling() {
    // Add smooth scrolling for anchor links
    const links = document.querySelectorAll('a[href^="#"]');

    links.forEach(link => {
        link.addEventListener('click', function (e) {
            e.preventDefault();

            const targetId = this.getAttribute('href');
            const targetSection = document.querySelector(targetId);

            if (targetSection) {
                const headerHeight = document.querySelector('.main-header').offsetHeight;
                const targetPosition = targetSection.offsetTop - headerHeight - 20;

                window.scrollTo({
                    top: targetPosition,
                    behavior: 'smooth'
                });
            }
        });
    });
}

function initEnhancedHoverEffects() {
    // Enhanced poster grid interactions
    const posters = document.querySelectorAll('.poster');
    posters.forEach(poster => {
        poster.addEventListener('mouseenter', function () {
            // Pause animations on hover
            this.style.animationPlayState = 'paused';

            // Add subtle glow effect
            this.style.filter = 'brightness(1.1) drop-shadow(0 0 20px rgba(255, 77, 77, 0.4))';
        });

        poster.addEventListener('mouseleave', function () {
            // Resume animations
            this.style.animationPlayState = 'running';
            this.style.filter = '';
        });
    });

    // Movie card enhanced interactions
    const movieCards = document.querySelectorAll('.movie-card');
    movieCards.forEach(card => {
        card.addEventListener('mouseenter', function () {
            // Add subtle parallax effect to poster
            const poster = this.querySelector('.movie-poster img');
            if (poster) {
                poster.style.transform = 'scale(1.08) translateY(-5px)';
            }
        });

        card.addEventListener('mouseleave', function () {
            const poster = this.querySelector('.movie-poster img');
            if (poster) {
                poster.style.transform = '';
            }
        });
    });

    // Stat cards counter animation
    const statNumbers = document.querySelectorAll('.stat-number');
    const statsObserver = new IntersectionObserver(function (entries) {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                animateCounter(entry.target);
            }
        });
    }, { threshold: 0.5 });

    statNumbers.forEach(number => {
        statsObserver.observe(number);
    });
}

function animateCounter(element) {
    const text = element.textContent;
    const number = parseInt(text.replace(/[^\d]/g, ''));
    const suffix = text.replace(/[\d,]/g, '');

    let current = 0;
    const increment = number / 50; // Animation duration control
    const timer = setInterval(() => {
        current += increment;
        if (current >= number) {
            current = number;
            clearInterval(timer);
        }

        // Format number with commas if needed
        let displayNumber = Math.floor(current);
        if (displayNumber >= 1000) {
            displayNumber = displayNumber.toLocaleString();
        }

        element.textContent = displayNumber + suffix;
    }, 30);
}

// Utility function for notification messages
function showNotification(message, type = 'info') {
    // Create notification element
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.innerHTML = `
        <div class="notification-content">
            <span class="notification-message">${message}</span>
            <button class="notification-close">&times;</button>
        </div>
    `;

    // Add notification styles
    notification.style.cssText = `
        position: fixed;
        top: 100px;
        right: 20px;
        background: ${type === 'success' ? 'linear-gradient(135deg, #4CAF50, #45a049)' : 'linear-gradient(135deg, #ff4d4d, #d92626)'};
        color: white;
        padding: 15px 20px;
        border-radius: 8px;
        box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
        z-index: 10000;
        min-width: 300px;
        transform: translateX(400px);
        transition: transform 0.3s cubic-bezier(0.25, 0.46, 0.45, 0.94);
    `;

    document.body.appendChild(notification);

    // Animate in
    setTimeout(() => {
        notification.style.transform = 'translateX(0)';
    }, 100);

    // Add close functionality
    const closeBtn = notification.querySelector('.notification-close');
    closeBtn.addEventListener('click', () => {
        notification.style.transform = 'translateX(400px)';
        setTimeout(() => {
            document.body.removeChild(notification);
        }, 300);
    });

    // Auto-remove after 4 seconds
    setTimeout(() => {
        if (document.body.contains(notification)) {
            notification.style.transform = 'translateX(400px)';
            setTimeout(() => {
                document.body.removeChild(notification);
            }, 300);
        }
    }, 4000);
}

// Enhanced scroll-based header effects
window.addEventListener('scroll', function () {
    const header = document.querySelector('.main-header');
    const scrolled = window.pageYOffset;
    const rate = scrolled * -0.5;

    // Add subtle background opacity change on scroll
    if (scrolled > 100) {
        header.style.background = 'rgba(0, 0, 0, 0.95)';
        header.style.backdropFilter = 'blur(20px)';
    } else {
        header.style.background = '#000000';
        header.style.backdropFilter = 'none';
    }
});

// Parallax effect for hero background
window.addEventListener('scroll', function () {
    const heroSection = document.querySelector('.hero-section');
    if (heroSection) {
        const scrolled = window.pageYOffset;
        const rate = scrolled * -0.2;
        heroSection.style.transform = `translateY(${rate}px)`;
    }
});

// Performance optimization: Throttle scroll events
function throttle(func, limit) {
    let inThrottle;
    return function () {
        const args = arguments;
        const context = this;
        if (!inThrottle) {
            func.apply(context, args);
            inThrottle = true;
            setTimeout(() => inThrottle = false, limit);
        }
    };
}