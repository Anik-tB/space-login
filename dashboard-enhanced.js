/* ========================================
   SAFESPACE DASHBOARD - ENHANCED INTERACTIONS
   ======================================== */

class SafeSpaceDashboard {
  constructor() {
    this.currentTheme = 'dark';
    this.isLoading = false;
    this.notifications = [];
    this.init();
  }

  init() {
    this.setupTheme();
    this.setupAnimations();
    this.setupMicrointeractions();
    this.setupAccessibility();
    this.setupKeyboardShortcuts();
    this.setupSmoothScrolling();
  }

  /* ========================================
       THEME MANAGEMENT
       ======================================== */

  setupTheme() {
    // Load saved theme preference
    const savedTheme = localStorage.getItem('safespace-theme') || 'dark';
    this.setTheme(savedTheme);

    // Theme toggle functionality
    const themeToggle = document.getElementById('theme-toggle');
    if (themeToggle) {
      themeToggle.addEventListener('click', () => {
        this.toggleTheme();
      });
    }

    // Auto-detect system preference
    if (!localStorage.getItem('safespace-theme')) {
      const prefersDark = window.matchMedia(
        '(prefers-color-scheme: dark)'
      ).matches;
      this.setTheme(prefersDark ? 'dark' : 'light');
    }

    // Listen for system theme changes
    window
      .matchMedia('(prefers-color-scheme: dark)')
      .addEventListener('change', (e) => {
        if (!localStorage.getItem('safespace-theme')) {
          this.setTheme(e.matches ? 'dark' : 'light');
        }
      });
  }

  setTheme(theme) {
    this.currentTheme = theme;
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem('safespace-theme', theme);

    // Update theme toggle button
    const themeToggle = document.getElementById('theme-toggle');
    if (themeToggle) {
      const icon = themeToggle.querySelector('i');
      if (icon) {
        icon.setAttribute('data-lucide', theme === 'dark' ? 'sun' : 'moon');
        lucide.createIcons();
      }
    }

    // Update meta theme color
    const metaThemeColor = document.querySelector('meta[name="theme-color"]');
    if (metaThemeColor) {
      metaThemeColor.setAttribute(
        'content',
        theme === 'dark' ? '#0b1c30' : '#f8fafc'
      );
    }

    // Update favicon based on theme
    this.updateFavicon(theme);

    // Trigger theme change event for other components
    window.dispatchEvent(new CustomEvent('themechange', { detail: { theme } }));
  }

  toggleTheme() {
    const newTheme = this.currentTheme === 'dark' ? 'light' : 'dark';

    // Create smooth transition overlay
    this.createThemeTransition(newTheme);

    // Delay theme change for smooth transition
    setTimeout(() => {
      this.setTheme(newTheme);

      // Remove transition overlay
      setTimeout(() => {
        this.removeThemeTransition();
      }, 300);
    }, 150);
  }

  createThemeTransition(newTheme) {
    // Remove existing transition overlay
    this.removeThemeTransition();

    const overlay = document.createElement('div');
    overlay.className = 'theme-transition';
    overlay.id = 'theme-transition-overlay';

    // Set the new theme's background gradient
    const root = document.documentElement;
    const oldTheme = root.getAttribute('data-theme') || 'dark';

    // Temporarily set new theme for overlay
    root.setAttribute('data-theme', newTheme);
    overlay.style.background = getComputedStyle(
      document.documentElement
    ).getPropertyValue('--bg-gradient');

    // Restore old theme
    root.setAttribute('data-theme', oldTheme);

    document.body.appendChild(overlay);

    // Trigger transition
    requestAnimationFrame(() => {
      overlay.classList.add('active');
    });
  }

  removeThemeTransition() {
    const overlay = document.getElementById('theme-transition-overlay');
    if (overlay) {
      overlay.classList.remove('active');
      setTimeout(() => {
        overlay.remove();
      }, 300);
    }
  }

  updateFavicon(theme) {
    const favicon = document.querySelector('link[rel="icon"]');
    if (favicon) {
      const iconColor = theme === 'dark' ? '#2ec4b6' : '#0d9488';
      const svgIcon = `<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><defs><linearGradient id='grad' x1='0%' y1='0%' x2='100%' y2='100%'><stop offset='0%' style='stop-color:${iconColor};stop-opacity:1' /><stop offset='100%' style='stop-color:${
        theme === 'dark' ? '#3aaed8' : '#0891b2'
      };stop-opacity:1' /></linearGradient></defs><text y='.9em' font-size='90' fill='url(#grad)'>🛡️</text></svg>`;
      favicon.href = `data:image/svg+xml,${encodeURIComponent(svgIcon)}`;
    }
  }

  // Enhanced theme-aware color utilities
  getThemeColor(colorName) {
    const root = document.documentElement;
    return getComputedStyle(root).getPropertyValue(`--${colorName}`).trim();
  }

  getContrastColor(backgroundColor) {
    // Simple contrast calculation
    const hex = backgroundColor.replace('#', '');
    const r = parseInt(hex.substr(0, 2), 16);
    const g = parseInt(hex.substr(2, 2), 16);
    const b = parseInt(hex.substr(4, 2), 16);
    const brightness = (r * 299 + g * 587 + b * 114) / 1000;
    return brightness > 128 ? '#000000' : '#ffffff';
  }

  // Theme-aware component updates
  updateComponentThemes() {
    // Update charts if they exist
    if (window.chartInstances) {
      window.chartInstances.forEach((chart) => {
        if (chart && typeof chart.update === 'function') {
          chart.update();
        }
      });
    }

    // Update any custom components
    this.updateCustomComponents();
  }

  updateCustomComponents() {
    // Update progress bars
    const progressBars = document.querySelectorAll('.progress-bar');
    progressBars.forEach((bar) => {
      const progress = bar.getAttribute('data-progress');
      if (progress) {
        bar.style.background = `linear-gradient(90deg, ${this.getThemeColor(
          'accent-cyan'
        )} ${progress}%, transparent ${progress}%)`;
      }
    });

    // Update status indicators
    const statusDots = document.querySelectorAll('.status-dot');
    statusDots.forEach((dot) => {
      const status = dot.parentElement.classList.contains('online')
        ? 'status-online'
        : dot.parentElement.classList.contains('warning')
        ? 'status-warning'
        : dot.parentElement.classList.contains('offline')
        ? 'status-error'
        : 'status-info';
      dot.style.background = this.getThemeColor(status);
      dot.style.boxShadow = `0 0 10px ${this.getThemeColor(status)}`;
    });

    // Update glass morphism effects
    this.updateGlassEffects();
  }

  updateGlassEffects() {
    const glassElements = document.querySelectorAll(
      '.card, .welcome-section, .mission-control, .activity-section'
    );
    glassElements.forEach((element) => {
      // Refresh backdrop filter
      element.style.backdropFilter = `blur(${this.getThemeColor(
        'glass-blur'
      )})`;

      // Update border colors
      element.style.borderColor = this.getThemeColor('glass-border');

      // Update background
      element.style.background = this.getThemeColor('glass-bg');
    });
  }

  /* ========================================
       ANIMATIONS & MICROINTERACTIONS
       ======================================== */

  setupAnimations() {
    // Intersection Observer for scroll animations
    const observerOptions = {
      threshold: 0.1,
      rootMargin: '0px 0px -50px 0px',
    };

    const observer = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add('animate-fade-in');
          entry.target.style.opacity = '1';
          entry.target.style.transform = 'translateY(0)';
        }
      });
    }, observerOptions);

    // Observe all animated elements
    document.querySelectorAll('.animate-on-scroll').forEach((el) => {
      el.style.opacity = '0';
      el.style.transform = 'translateY(30px)';
      el.style.transition =
        'opacity 0.8s cubic-bezier(0.22, 1, 0.36, 1), transform 0.8s cubic-bezier(0.22, 1, 0.36, 1)';
      observer.observe(el);
    });

    // Stagger animations for cards
    this.staggerCardAnimations();
  }

  staggerCardAnimations() {
    const cards = document.querySelectorAll('.card');
    cards.forEach((card, index) => {
      card.style.animationDelay = `${index * 0.15}s`;
      card.classList.add('animate-slide-up');
    });
  }

  setupMicrointeractions() {
    // Button ripple effects
    this.setupRippleEffects();

    // Card hover effects
    this.setupCardHoverEffects();

    // Loading states
    this.setupLoadingStates();

    // Toast notifications
    this.setupToastSystem();

    // Tooltip system
    //this.setupTooltips();
  }

  setupRippleEffects() {
    document.addEventListener('click', (e) => {
      const button = e.target.closest('.btn');
      if (button) {
        this.createRipple(button, e);
      }
    });
  }

  createRipple(button, event) {
    const ripple = document.createElement('span');
    const rect = button.getBoundingClientRect();
    const size = Math.max(rect.width, rect.height);
    const x = event.clientX - rect.left - size / 2;
    const y = event.clientY - rect.top - size / 2;

    ripple.style.cssText = `
            position: absolute;
            width: ${size}px;
            height: ${size}px;
            left: ${x}px;
            top: ${y}px;
            background: rgba(255, 255, 255, 0.3);
            border-radius: 50%;
            transform: scale(0);
            animation: ripple 0.6s linear;
            pointer-events: none;
        `;

    button.style.position = 'relative';
    button.style.overflow = 'hidden';
    button.appendChild(ripple);

    setTimeout(() => {
      ripple.remove();
    }, 600);
  }

  setupCardHoverEffects() {
    const cards = document.querySelectorAll('.card');
    cards.forEach((card) => {
      card.addEventListener('mouseenter', () => {
        this.animateCardHover(card, true);
      });

      card.addEventListener('mouseleave', () => {
        this.animateCardHover(card, false);
      });
    });
  }

  animateCardHover(card, isHovering) {
    const icon = card.querySelector('.card-icon');
    const content = card.querySelector('.card-content');

    if (isHovering) {
      card.style.transition = 'transform 0.5s cubic-bezier(0.22, 1, 0.36, 1)';
      card.style.transform = 'translateY(-10px) scale(1.04)';
      if (icon) icon.style.transform = 'scale(1.12) rotate(6deg)';
      if (content) content.style.transform = 'translateY(-3px)';
    } else {
      card.style.transition = 'transform 0.5s cubic-bezier(0.22, 1, 0.36, 1)';
      card.style.transform = 'translateY(0) scale(1)';
      if (icon) icon.style.transform = 'scale(1) rotate(0deg)';
      if (content) content.style.transform = 'translateY(0)';
    }
  }

  setupLoadingStates() {
    // Show loading state for async operations
    this.showLoading = (element) => {
      element.classList.add('loading');
      element.style.pointerEvents = 'none';

      const spinner = document.createElement('div');
      spinner.className = 'spinner';
      element.appendChild(spinner);
    };

    this.hideLoading = (element) => {
      element.classList.remove('loading');
      element.style.pointerEvents = 'auto';

      const spinner = element.querySelector('.spinner');
      if (spinner) spinner.remove();
    };
  }



  setupToastSystem() {
    this.showToast = (message, type = 'info', duration = 3000) => {
      const toast = document.createElement('div');
      toast.className = `toast toast-${type}`;
      toast.innerHTML = `
                <div class="toast-content">
                    <i data-lucide="${this.getToastIcon(type)}"></i>
                    <span>${message}</span>
                </div>
                <button class="toast-close" onclick="this.parentElement.remove()">
                    <i data-lucide="x"></i>
                </button>
            `;

      document.body.appendChild(toast);
      lucide.createIcons();

      // Animate in
      setTimeout(() => {
        toast.classList.add('toast-show');
      }, 100);

      // Auto remove
      setTimeout(() => {
        toast.classList.remove('toast-show');
        setTimeout(() => {
          if (toast.parentElement) {
            toast.remove();
          }
        }, 300);
      }, duration);
    };

    this.getToastIcon = (type) => {
      const icons = {
        success: 'check-circle',
        error: 'alert-circle',
        warning: 'alert-triangle',
        info: 'info',
      };
      return icons[type] || 'info';
    };
  }

 /* ========================================
       SINGLE INSTANCE TOOLTIP SYSTEM
     ======================================== */

  setupTooltips() {
    // 1. Clean up any existing tooltips from previous page loads
    document.querySelectorAll('.tooltip').forEach(el => el.remove());

    // 2. Create ONE single tooltip element that we will reuse
    this.tooltipElement = document.createElement('div');
    this.tooltipElement.className = 'tooltip';
    document.body.appendChild(this.tooltipElement);

    // 3. Attach listeners to all buttons
    const tooltipTargets = document.querySelectorAll('[data-tooltip]');

    tooltipTargets.forEach((element) => {
      element.addEventListener('mouseenter', (e) => {
        // Show the single tooltip
        this.showTooltip(e.target, e.target.dataset.tooltip);
      });

      element.addEventListener('mouseleave', () => {
        this.hideTooltip();
      });

      element.addEventListener('mousedown', () => {
        this.hideTooltip();
      });
    });

    // 4. Safety Nets: Hide immediately on scroll or resize
    window.addEventListener('scroll', () => this.hideTooltip(), { passive: true });
    window.addEventListener('resize', () => this.hideTooltip());
  }

  showTooltip(element, text) {
    if (!text) return;

    // Update the text of our SINGLE tooltip
    this.tooltipElement.textContent = text;

    // Calculate Position
    const rect = element.getBoundingClientRect();

    // Since your header is fixed, we use fixed positioning calculations
    // but the tooltip itself is absolute relative to the body.
    const scrollY = window.scrollY || window.pageYOffset;
    const scrollX = window.scrollX || window.pageXOffset;

    // Apply positioning
    this.tooltipElement.style.left = (rect.left + scrollX + rect.width / 2 - this.tooltipElement.offsetWidth / 2) + 'px';
    this.tooltipElement.style.top = (rect.top + scrollY - this.tooltipElement.offsetHeight - 8) + 'px';

    // Make it visible
    // We use requestAnimationFrame to ensure the position applies before the fade-in
    requestAnimationFrame(() => {
        this.tooltipElement.classList.add('tooltip-show');
    });
  }

  hideTooltip() {
    // Just hide the single element, don't destroy it
    if (this.tooltipElement) {
        this.tooltipElement.classList.remove('tooltip-show');
    }
  }

  /* ========================================
       DATA VISUALIZATION
       ======================================== */







  setupCounters() {
    const counters = document.querySelectorAll('.counter');
    counters.forEach((counter) => {
      const target = parseInt(counter.dataset.target) || 0;
      const duration = parseInt(counter.dataset.duration) || 2000;
      this.animateCounter(counter, target, duration);
    });
  }

  animateCounter(element, target, duration) {
    let start = 0;
    const increment = target / (duration / 16);

    const timer = setInterval(() => {
      start += increment;
      if (start >= target) {
        start = target;
        clearInterval(timer);
      }
      element.textContent = Math.floor(start).toLocaleString();
    }, 16);
  }

  /* ========================================
       ACCESSIBILITY FEATURES
       ======================================== */

  setupAccessibility() {
    // Skip to main content
    this.setupSkipLinks();

    // Focus management
    this.setupFocusManagement();

    // Screen reader announcements
    this.setupScreenReaderAnnouncements();

    // High contrast mode detection
    this.setupHighContrastMode();
  }

  setupSkipLinks() {
    const skipLink = document.createElement('a');
    skipLink.href = '#main-content';
    skipLink.className = 'skip-link sr-only focus:not-sr-only';
    skipLink.textContent = 'Skip to main content';
    document.body.insertBefore(skipLink, document.body.firstChild);
  }

  setupFocusManagement() {
    // Trap focus in modals
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Tab') {
        const modal = document.querySelector('.modal[aria-hidden="false"]');
        if (modal) {
          this.trapFocus(modal, e);
        }
      }
    });
  }

  trapFocus(element, event) {
    const focusableElements = element.querySelectorAll(
      'button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])'
    );
    const firstElement = focusableElements[0];
    const lastElement = focusableElements[focusableElements.length - 1];

    if (event.shiftKey) {
      if (document.activeElement === firstElement) {
        lastElement.focus();
        event.preventDefault();
      }
    } else {
      if (document.activeElement === lastElement) {
        firstElement.focus();
        event.preventDefault();
      }
    }
  }

  setupScreenReaderAnnouncements() {
    this.announceToScreenReader = (message) => {
      const announcement = document.createElement('div');
      announcement.setAttribute('aria-live', 'polite');
      announcement.setAttribute('aria-atomic', 'true');
      announcement.className = 'sr-only';
      announcement.textContent = message;

      document.body.appendChild(announcement);

      setTimeout(() => {
        if (announcement.parentElement) {
          announcement.remove();
        }
      }, 1000);
    };
  }

  setupHighContrastMode() {
    const mediaQuery = window.matchMedia('(prefers-contrast: high)');
    const handleContrastChange = (e) => {
      document.body.classList.toggle('high-contrast', e.matches);
    };

    mediaQuery.addListener(handleContrastChange);
    handleContrastChange(mediaQuery);
  }

  /* ========================================
       KEYBOARD SHORTCUTS
       ======================================== */

  setupKeyboardShortcuts() {
    document.addEventListener('keydown', (e) => {
      // Don't trigger shortcuts when typing in inputs
      if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') {
        return;
      }

      // Ctrl/Cmd + K: Quick actions menu
      if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
        e.preventDefault();
        this.showQuickActions();
      }

      // Ctrl/Cmd + R: Report incident
      if ((e.ctrlKey || e.metaKey) && e.key === 'r') {
        e.preventDefault();
        window.location.href = 'report_incident.php';
      }

      // Ctrl/Cmd + A: View alerts
      if ((e.ctrlKey || e.metaKey) && e.key === 'a') {
        e.preventDefault();
        window.location.href = 'community_alerts.php';
      }

      // Ctrl/Cmd + S: Safe spaces
      if ((e.ctrlKey || e.metaKey) && e.key === 's') {
        e.preventDefault();
        window.location.href = 'safe_space_nearby.php';
      }

      // Escape: Close modals/dropdowns
      if (e.key === 'Escape') {
        this.closeAllModals();
      }

      // Alt + T: Toggle theme
      if (e.altKey && e.key === 't') {
        e.preventDefault();
        this.toggleTheme();
      }
    });
  }

  showQuickActions() {
    const quickActions = document.createElement('div');
    quickActions.className = 'quick-actions-modal';
    quickActions.innerHTML = `
            <div class="quick-actions-content">
                <button class="quick-actions-close" onclick="window.safeSpaceDashboard.closeAllModals()"></button>
                <h2 class="quick-actions-title">Quick Actions</h2>
                <div class="quick-actions-grid">
                    <button onclick="window.location.href='report_incident.php'">
                        <i data-lucide="alert-triangle"></i>
                        Report Incident
                    </button>
                    <button onclick="window.location.href='community_alerts.php'">
                        <i data-lucide="bell"></i>
                        View Alerts
                    </button>
                    <button onclick="window.location.href='safe_space_nearby.php'">
                        <i data-lucide="map-pin"></i>
                        Safe Spaces
                    </button>
                    <button onclick="window.location.href='my_reports.php'">
                        <i data-lucide="folder-open"></i>
                        My Reports
                    </button>
                </div>
            </div>
        `;

    document.body.appendChild(quickActions);
    lucide.createIcons();

    // Add click outside to close
    quickActions.addEventListener('click', (e) => {
      if (e.target === quickActions) {
        this.closeAllModals();
      }
    });

    // Add click outside to close (alternative method)
    const handleBackgroundClick = (e) => {
      if (e.target.classList.contains('quick-actions-modal')) {
        this.closeAllModals();
      }
    };
    quickActions.addEventListener('click', handleBackgroundClick);

    // Add escape key to close
    const handleEscape = (e) => {
      if (e.key === 'Escape') {
        this.closeAllModals();
        document.removeEventListener('keydown', handleEscape);
      }
    };
    document.addEventListener('keydown', handleEscape);

    setTimeout(() => {
      quickActions.classList.add('quick-actions-show');
    }, 100);
  }

  closeAllModals() {
    document
      .querySelectorAll('.modal, .quick-actions-modal')
      .forEach((modal) => {
        modal.classList.remove('modal-show', 'quick-actions-show');
        setTimeout(() => {
          if (modal.parentElement) {
            modal.remove();
          }
        }, 300);
      });
  }

  /* ========================================
       SERVICE WORKER & OFFLINE SUPPORT
       ======================================== */


  /* ========================================
       REAL-TIME UPDATES
       ======================================== */



  /* ========================================
       ADVANCED CHARTING & ANALYTICS
       ======================================== */






















  // Format absolute local time consistently





  /**
 * Renders a single activity item into the timeline.
 * This will be used by our new filter function.
 */

/**
 * Formats an absolute local time for display.
 */
formatAbsoluteLocalTime(ms) {
    try {
        const d = new Date(ms);
        // Using a clear, standard format
        return d.toLocaleString('en-US', {
            year: 'numeric',
            month: 'short',
            day: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            hour12: true,
        });
    } catch (e) {
        return 'Unknown time';
    }
}
/**
 * Loads and displays activity based on the selected filter.
 */




  /* ========================================
       UTILITY METHODS
       ======================================== */

  // Debounce function for performance
  debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
      const later = () => {
        clearTimeout(timeout);
        func(...args);
      };
      clearTimeout(timeout);
      timeout = setTimeout(later, wait);
    };
  }

  // Throttle function for performance
  throttle(func, limit) {
    let inThrottle;
    return function () {
      const args = arguments;
      const context = this;
      if (!inThrottle) {
        func.apply(context, args);
        inThrottle = true;
        setTimeout(() => (inThrottle = false), limit);
      }
    };
  }

  // Format numbers with commas
  formatNumber(num) {
    return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  }

  // Format relative time with improved accuracy

  // Parse various possible time formats to Date

  setupSmoothScrolling() {
    // Enhanced smooth scrolling for anchor links
    document.querySelectorAll('a[href^="#"]').forEach((anchor) => {
      anchor.addEventListener('click', function (e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) {
          target.scrollIntoView({
            behavior: 'smooth',
            block: 'start',
            inline: 'nearest',
          });
        }
      });
    });

    // Smooth scrolling for programmatic navigation
    this.smoothScrollTo = (element, duration = 800) => {
      const targetPosition = element.offsetTop - 100; // Account for header
      const startPosition = window.pageYOffset;
      const distance = targetPosition - startPosition;
      let startTime = null;

      function animation(currentTime) {
        if (startTime === null) startTime = currentTime;
        const timeElapsed = currentTime - startTime;
        const run = this.easeInOutCubic(
          timeElapsed,
          startPosition,
          distance,
          duration
        );
        window.scrollTo(0, run);
        if (timeElapsed < duration) requestAnimationFrame(animation);
      }

      this.easeInOutCubic = (t, b, c, d) => {
        t /= d / 2;
        if (t < 1) return (c / 2) * t * t * t + b;
        t -= 2;
        return (c / 2) * (t * t * t + 2) + b;
      };

      requestAnimationFrame(animation);
    };

    // Add momentum scrolling for touch devices
    if ('ontouchstart' in window) {
      document.addEventListener('touchstart', () => {
        document.body.style.webkitOverflowScrolling = 'touch';
      });
    }

    // Smooth scroll restoration
    if ('scrollRestoration' in history) {
      history.scrollRestoration = 'manual';
    }

    // Add scroll progress indicator
    this.setupScrollProgress();
  }



  setupScrollProgress() {
    const progressBar = document.createElement('div');
    progressBar.className = 'scroll-progress';
    progressBar.style.cssText = `
      position: fixed;
      top: 0;
      left: 0;
      width: 0%;
      height: 3px;
      background: linear-gradient(90deg, var(--accent-cyan), var(--accent-teal));
      z-index: 9999;
      transition: width 0.1s ease;
    `;
    document.body.appendChild(progressBar);

    window.addEventListener('scroll', () => {
      const scrollTop = window.pageYOffset;
      const docHeight = document.body.scrollHeight - window.innerHeight;
      const scrollPercent = (scrollTop / docHeight) * 100;
      progressBar.style.width = scrollPercent + '%';
    });
  }
}

// Initialize dashboard when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
  window.safeSpaceDashboard = new SafeSpaceDashboard();
});

// Export for use in other modules
if (typeof module !== 'undefined' && module.exports) {
  module.exports = SafeSpaceDashboard;
}