'use strict';
const cds = require('@sap/cds');
const LOG  = cds.log('BOMService');

module.exports = class BOMHierarchyService extends cds.ApplicationService {

  async init() {
    const { BOMHierarchy } = this.entities;

    // ─────────────────────────────────────────────────────────────────────
    //  BEFORE READ — validate mandatory filters
    //  PlanningVersion and OrganizationUnit MUST be supplied for main entity
    // ─────────────────────────────────────────────────────────────────────
    this.before('READ', BOMHierarchy, (req) => {
      const filter = req.query?.SELECT?.where;

      if (!filter) {
        // Block query if no filters at all — force filter bar usage
        req.reject(400, 'Mandatory filters PlanningVersion and OrganizationUnit are required.');
        return;
      }

      const filterStr = JSON.stringify(filter);
      const hasPlanningVersion  = filterStr.includes('PlanningVersion');
      const hasOrganizationUnit = filterStr.includes('OrganizationUnit');

      if (!hasPlanningVersion || !hasOrganizationUnit) {
        req.reject(400,
          'Mandatory filters missing. PlanningVersion and OrganizationUnit must be provided.'
        );
        return;
      }

      LOG.info('[BOM] Filters OK — executing hierarchy query');
    });

    // ─────────────────────────────────────────────────────────────────────
    //  AFTER READ — enrich tree hierarchy state
    // ─────────────────────────────────────────────────────────────────────
    this.after('READ', BOMHierarchy, (results) => {
      if (!Array.isArray(results) || results.length === 0) return;

      // Build set of all NodeIds that appear as a parent
      const parentIds = new Set(
        results
          .filter(r => r.ParentNodeId)
          .map(r => r.ParentNodeId)
      );

      results.forEach(row => {
        const hasChildren = parentIds.has(row.NodeId);
        if (!hasChildren) {
          row.IsLeaf        = true;
          row.DrilldownState = 'leaf';
        } else if (!row.DrilldownState || row.DrilldownState === 'leaf') {
          row.DrilldownState = 'expanded';
        }
      });
    });

    // ─────────────────────────────────────────────────────────────────────
    //  LotSize — coerce integer from OData string filter
    // ─────────────────────────────────────────────────────────────────────
    this.before('READ', BOMHierarchy, (req) => {
      const where = req.query?.SELECT?.where;
      if (where) {
        coerceLotSizeToInt(where);
      }
    });

    await super.init();
  }
};

// ── Recursively coerce LotSize filter values to Integer
function coerceLotSizeToInt(clause) {
  if (!Array.isArray(clause)) return;
  for (let i = 0; i < clause.length; i++) {
    const item = clause[i];
    if (item?.ref?.[0] === 'LotSize' && clause[i + 2]?.val !== undefined) {
      clause[i + 2].val = parseInt(clause[i + 2].val, 10);
    }
    if (Array.isArray(item)) coerceLotSizeToInt(item);
  }
}

