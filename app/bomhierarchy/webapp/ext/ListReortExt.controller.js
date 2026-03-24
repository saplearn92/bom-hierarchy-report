sap.ui.define([
    'sap/fe/core/PageController',
    'sap/m/MessageBox',
    'sap/m/MessageToast',
    'sap/ui/core/library'
  ], function (PageController, MessageBox, MessageToast, CoreLibrary) {
    'use strict';
  
    const ValueState = CoreLibrary.ValueState;
  
    return PageController.extend(
      'exa.gvc.BOMHierarchy.ext.controller.ListReportExt',
      {
        // ─────────────────────────────────────────────────────────────────
        //  State tracking
        // ─────────────────────────────────────────────────────────────────
        _oFilterBar   : null,
        _oFields      : {},
        _bTableVisible: false,
        _oTable       : null,
  
        // ─────────────────────────────────────────────────────────────────
        //  LIFECYCLE — onInit
        // ─────────────────────────────────────────────────────────────────
        onInit: function () {
          PageController.prototype.onInit.apply(this, arguments);
  
          // Hook into the view's after-render
          this.getView().addEventDelegate({
            onAfterRendering: this._onViewRendered.bind(this)
          }, this);
        },
  
        _onViewRendered: function () {
          // Debounce: let Fiori Elements finish rendering its internals
          setTimeout(() => {
            this._initializeFilterBar();
          }, 700);
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  INITIALIZE — find FilterBar, Table, attach all handlers
        // ─────────────────────────────────────────────────────────────────
        _initializeFilterBar: function () {
          const oView = this.getView();
  
          // ── Find FilterBar
          this._oFilterBar = this._findControl(oView, [
            'sap.fe.core.controls.FilterBar',
            'sap.ui.mdc.FilterBar'
          ]);
  
          if (!this._oFilterBar) {
            console.warn('[BOM] FilterBar not ready, retrying in 500ms...');
            setTimeout(() => this._initializeFilterBar(), 500);
            return;
          }
  
          // ── Find Table (to control show/hide)
          this._oTable = this._findControl(oView, [
            'sap.ui.table.TreeTable',
            'sap.ui.mdc.Table',
            'sap.m.Table'
          ]);
  
          // ── HIDE table on initial load — show only after GO is clicked
          this._hideTable();
  
          // ── Resolve all filter field references
          this._oFields = {
            planningVersion : this._getField('PlanningVersion'),
            year            : this._getField('Year'),
            period          : this._getField('Period'),
            orgUnit         : this._getField('OrganizationUnit'),
            productUnit     : this._getField('ProductUnit'),
            valuationType   : this._getField('ValuationType'),
            transactionType : this._getField('TransactionType'),
            lotSize         : this._getField('LotSize')
          };
  
          // ── Apply initial disabled states for dependent fields
          this._applyInitialStates();
  
          // ── Mark mandatory fields
          this._markMandatory(['planningVersion', 'orgUnit']);
  
          // ── Wire up cascading change handlers
          this._wireCascadeHandlers();
  
          // ── Intercept the FilterBar's search (GO button)
          this._interceptGoButton();
  
          console.log('[BOM] Filter bar initialized successfully.');
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  HIDE / SHOW TABLE
        //  Works by finding the section/container wrapping the table
        // ─────────────────────────────────────────────────────────────────
        _hideTable: function () {
          if (this._oTable) {
            // Hide the table control itself
            this._oTable.setVisible(false);
          }
  
          // Also hide the table toolbar/section via parent
          const oSection = this._findControl(this.getView(), [
            'sap.uxap.ObjectPageSection',
            'sap.fe.templates.listReport.controls.ListReportTable'
          ]);
          if (oSection) oSection.setVisible(false);
  
          this._bTableVisible = false;
          console.log('[BOM] Table hidden — waiting for GO click.');
        },
  
        _showTable: function () {
          if (this._oTable) {
            this._oTable.setVisible(true);
          }
  
          // Restore section
          const oSection = this._findControl(this.getView(), [
            'sap.uxap.ObjectPageSection',
            'sap.fe.templates.listReport.controls.ListReportTable'
          ]);
          if (oSection) oSection.setVisible(true);
  
          this._bTableVisible = true;
          console.log('[BOM] Table shown after GO.');
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  INTERCEPT GO BUTTON — attach to FilterBar search event
        //  This fires when the user clicks the "GO" / "Apply" button
        // ─────────────────────────────────────────────────────────────────
        _interceptGoButton: function () {
          if (!this._oFilterBar) return;
  
          // sap.ui.mdc.FilterBar fires 'search' event on GO click
          if (this._oFilterBar.attachSearch) {
            this._oFilterBar.attachSearch(this._onGoButtonPressed.bind(this));
            console.log('[BOM] Attached to FilterBar search (GO) event.');
          }
  
          // Also try 'filtersChanged' as a fallback
          if (this._oFilterBar.attachFiltersChanged) {
            // We do NOT block here — only on search
          }
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  GO BUTTON HANDLER — validate mandatory + show table
        // ─────────────────────────────────────────────────────────────────
        _onGoButtonPressed: function (oEvent) {
          const pvValue = this._getFieldValue('planningVersion');
          const ouValue = this._getFieldValue('orgUnit');
  
          const missingFields = [];
          if (!pvValue) missingFields.push('Planning Version');
          if (!ouValue) missingFields.push('Organization Unit');
  
          if (missingFields.length > 0) {
            // ── Block the search — cancel event
            if (oEvent && oEvent.preventDefault) {
              oEvent.preventDefault();
            }
  
            // ── Show mandatory field error
            this._setFieldError('planningVersion', !pvValue);
            this._setFieldError('orgUnit',         !ouValue);
  
            MessageBox.error(
              'Please fill in all mandatory filter fields before searching:\n\n' +
              missingFields.map(f => '   - ' + f).join('\n') +
              '\n\nThese fields are required to load the BOM Hierarchy.',
              {
                title      : 'Mandatory Filters Missing',
                styleClass : 'sapUiSizeCompact',
                onClose    : () => {
                  // Focus the first missing field
                  const firstMissing = !pvValue ? 'planningVersion' : 'orgUnit';
                  this._focusField(firstMissing);
                }
              }
            );
            return;
          }
  
          // ── All mandatory fields filled — clear any error states
          this._setFieldError('planningVersion', false);
          this._setFieldError('orgUnit',         false);
  
          // ── Show table (it was hidden on initial load)
          if (!this._bTableVisible) {
            this._showTable();
          }
  
          console.log('[BOM] GO clicked — mandatory filters validated. Table loading...');
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  INITIAL STATES — Year, Period, ProductUnit disabled on load
        // ─────────────────────────────────────────────────────────────────
        _applyInitialStates: function () {
          // Dependent on PlanningVersion
          this._setEnabled('year',        false);
          this._setEnabled('period',      false);
  
          // Dependent on OrgUnit
          this._setEnabled('productUnit', false);
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  CASCADING CHANGE HANDLERS
        // ─────────────────────────────────────────────────────────────────
        _wireCascadeHandlers: function () {
  
          // ── PlanningVersion → enables Year
          this._onFieldChange('planningVersion', (sValue) => {
            const hasVal = !!sValue;
  
            // Enable Year only when PlanningVersion is filled
            this._setEnabled('year', hasVal);
  
            // Always reset downstream when parent changes
            this._clearField('year');
            this._clearField('period');
            this._setEnabled('period', false);
  
            if (hasVal) {
              MessageToast.show(
                'Planning Version selected. Now select Year.',
                { duration: 2500 }
              );
            }
          });
  
          // ── Year → enables Period
          this._onFieldChange('year', (sValue) => {
            const hasVal = !!sValue;
  
            this._setEnabled('period', hasVal);
            this._clearField('period');
  
            if (hasVal) {
              MessageToast.show(
                'Year selected. Now select Period.',
                { duration: 2500 }
              );
            }
          });
  
          // ── OrganizationUnit → enables ProductUnit
          this._onFieldChange('orgUnit', (sValue) => {
            const hasVal = !!sValue;
  
            this._setEnabled('productUnit', hasVal);
            this._clearField('productUnit');
  
            if (hasVal) {
              MessageToast.show(
                'Organization Unit selected. Now select Product Unit.',
                { duration: 2500 }
              );
            }
          });
  
          // ── PlanningVersion / OrgUnit change: clear GO error states
          this._onFieldChange('planningVersion', (sValue) => {
            if (sValue) this._setFieldError('planningVersion', false);
          });
          this._onFieldChange('orgUnit', (sValue) => {
            if (sValue) this._setFieldError('orgUnit', false);
          });
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  MARK MANDATORY — add visual required indicator
        // ─────────────────────────────────────────────────────────────────
        _markMandatory: function (aFieldKeys) {
          aFieldKeys.forEach(key => {
            const oField = this._oFields[key];
            if (!oField) return;
  
            // Try setting required on the field itself
            if (oField.setRequired) oField.setRequired(true);
  
            // Walk inner controls
            oField.findAggregatedObjects(true, ctrl => {
              if (ctrl.setRequired) ctrl.setRequired(true);
              return false;
            });
          });
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  ERROR STATE — set/clear ValueState Error on a field
        // ─────────────────────────────────────────────────────────────────
        _setFieldError: function (sKey, bError) {
          const oField = this._oFields[sKey];
          if (!oField) return;
  
          const state   = bError ? ValueState.Error   : ValueState.None;
          const message = bError ? 'This field is mandatory' : '';
  
          const applyState = (ctrl) => {
            if (ctrl.setValueState)        ctrl.setValueState(state);
            if (ctrl.setValueStateText)    ctrl.setValueStateText(message);
          };
  
          applyState(oField);
          oField.findAggregatedObjects(true, ctrl => {
            applyState(ctrl);
            return false;
          });
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  FOCUS — programmatically focus a filter field
        // ─────────────────────────────────────────────────────────────────
        _focusField: function (sKey) {
          const oField = this._oFields[sKey];
          if (!oField) return;
          if (oField.focus) { oField.focus(); return; }
          oField.findAggregatedObjects(true, ctrl => {
            if (ctrl.focus) { ctrl.focus(); return true; }
          });
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  ENABLE / DISABLE a filter field
        // ─────────────────────────────────────────────────────────────────
        _setEnabled: function (sKey, bEnabled) {
          const oField = this._oFields[sKey];
          if (!oField) return;
  
          if (oField.setEnabled)  oField.setEnabled(bEnabled);
          if (oField.setEditable) oField.setEditable(bEnabled);
  
          oField.findAggregatedObjects(true, ctrl => {
            if (ctrl.setEnabled)  ctrl.setEnabled(bEnabled);
            if (ctrl.setEditable) ctrl.setEditable(bEnabled);
            return false;
          });
  
          console.log('[BOM] Field', sKey, bEnabled ? 'ENABLED' : 'DISABLED');
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  CLEAR — reset a filter field value (conditions)
        // ─────────────────────────────────────────────────────────────────
        _clearField: function (sKey) {
          const oField = this._oFields[sKey];
          if (!oField) return;
  
          if (oField.setConditions) oField.setConditions([]);
  
          oField.findAggregatedObjects(true, ctrl => {
            if (ctrl.setValue)  ctrl.setValue('');
            if (ctrl.setTokens) ctrl.setTokens([]);
            if (ctrl.setSelectedKey) ctrl.setSelectedKey('');
            return false;
          });
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  GET CURRENT VALUE of a filter field
        // ─────────────────────────────────────────────────────────────────
        _getFieldValue: function (sKey) {
          const oField = this._oFields[sKey];
          if (!oField) return null;
  
          // MDC FilterField stores values as conditions
          if (oField.getConditions) {
            const conds = oField.getConditions();
            if (conds && conds.length > 0) {
              return conds[0].values?.[0] ?? null;
            }
          }
  
          // Fallback: inner control
          let sVal = null;
          oField.findAggregatedObjects(true, ctrl => {
            sVal = ctrl.getValue?.()
                || ctrl.getSelectedKey?.()
                || null;
            if (sVal) return true;
          });
          return sVal;
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  ATTACH CHANGE — listen to condition changes on a FilterField
        // ─────────────────────────────────────────────────────────────────
        _onFieldChange: function (sKey, fnCallback) {
          const oField = this._oFields[sKey];
          if (!oField) return;
  
          // Primary: MDC conditionChange
          if (oField.attachConditionChange) {
            oField.attachConditionChange(() => {
              const sVal = this._getFieldValue(sKey);
              fnCallback(sVal || '');
            });
            return;
          }
  
          // Fallback: inner Input change
          oField.findAggregatedObjects(true, ctrl => {
            if (ctrl.attachChange) {
              ctrl.attachChange(oEvent => {
                fnCallback(oEvent.getParameter('value') || '');
              });
              return true;
            }
            if (ctrl.attachSelectionChange) {
              ctrl.attachSelectionChange(oEvent => {
                const item = oEvent.getParameter('selectedItem');
                fnCallback(item ? item.getKey() : '');
              });
              return true;
            }
          });
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  FIND FILTER FIELD by property/field name
        // ─────────────────────────────────────────────────────────────────
        _getField: function (sPropertyName) {
          if (!this._oFilterBar) return null;
  
          let oFound = null;
  
          // Try getFilterItems() API
          const aItems = this._oFilterBar.getFilterItems?.()
                      || this._oFilterBar.getAggregation?.('filterItems')
                      || [];
  
          oFound = aItems.find(item =>
            (item.getName?.()        === sPropertyName) ||
            (item.getPropertyKey?.() === sPropertyName)
          ) || null;
  
          // Deep search fallback
          if (!oFound) {
            this._oFilterBar.findAggregatedObjects(true, ctrl => {
              const sId   = ctrl.getId?.()          || '';
              const sName = ctrl.getName?.()         || '';
              const sKey  = ctrl.getPropertyKey?.()  || '';
              if (
                sId.includes(sPropertyName) ||
                sName === sPropertyName     ||
                sKey  === sPropertyName
              ) {
                const type = ctrl.getMetadata().getName();
                if (
                  type.includes('FilterField') ||
                  type.includes('FilterItem')  ||
                  type.includes('mdc.Field')
                ) {
                  oFound = ctrl;
                  return true;
                }
              }
            });
          }
  
          if (!oFound) {
            console.warn('[BOM] Could not find filter field for:', sPropertyName);
          }
  
          return oFound;
        },
  
        // ─────────────────────────────────────────────────────────────────
        //  FIND CONTROL — generic control finder by type list
        // ─────────────────────────────────────────────────────────────────
        _findControl: function (oRoot, aTypeNames) {
          let oFound = null;
          oRoot.findAggregatedObjects(true, ctrl => {
            const sType = ctrl.getMetadata().getName();
            if (aTypeNames.includes(sType)) {
              oFound = ctrl;
              return true;
            }
          });
          return oFound;
        }
      }
    );
  });
  