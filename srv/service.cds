
using com.bom as bom from '../db/schema';

// ─────────────────────────────────────────────────────────────────────────────
//  BOM Hierarchy OData V4 Service
// ─────────────────────────────────────────────────────────────────────────────
service BOMHierarchyService @(path: '/odata/v4/bom') {

  // ── Main Tree Table Entity
  entity BOMHierarchy as projection on bom.BOMHierarchyNode;


  // ─────────────────────────────────────────────────────────────────────────
  //  PlanningVersions — no dependency, always loaded
  // ─────────────────────────────────────────────────────────────────────────
  entity PlanningVersions as select distinct
    PlanningVersion as value,
    Description as text
  from bom.PlanningVersions
  order by value;

  // ─────────────────────────────────────────────────────────────────────────
  //  Years — dependent on PlanningVersion
  //  OData filter: /Years?$filter=PlanningVersion eq 'BBP'
  // ─────────────────────────────────────────────────────────────────────────
  entity Years as select distinct
    PlanningVersion,
    Year as value,
    Year as text
  from bom.Years
  order by value;

  // ─────────────────────────────────────────────────────────────────────────
  //  Periods — dependent on PlanningVersion + Year
  //  OData filter: /Periods?$filter=PlanningVersion eq 'BBP' and Year eq '2024'
  // ─────────────────────────────────────────────────────────────────────────
  entity Periods as select distinct
    PlanningVersion,
    Year,
    Period as value,
    Period as text
  from bom.Periods
  order by value;

  // ─────────────────────────────────────────────────────────────────────────
  //  OrganizationUnits — no dependency, always loaded
  // ─────────────────────────────────────────────────────────────────────────
  entity OrganizationUnits as select distinct
    OrganizationUnit     as value,
    Description as text
  from bom.OrganizationUnits
  order by value;

  // ─────────────────────────────────────────────────────────────────────────
  //  ProductUnits — dependent on OrganizationUnit
  //  OData filter: /ProductUnits?$filter=OrganizationUnit eq 'DE01'
  // ─────────────────────────────────────────────────────────────────────────
  entity ProductUnits as select distinct
    OrganizationUnit,
    ProductUnit     as value,
    Description as text
  from bom.ProductUnits
  order by value;

  

  // ─────────────────────────────────────────────────────────────────────────
  //  ValuationTypes — dependent on OrganizationUnit and ProductUnit
  // ─────────────────────────────────────────────────────────────────────────
  entity ValuationTypes as select distinct
    ValuationType as value,
    OrganizationUnit,
    ProductUnit,
    Description as text
  from bom.ValuationTypes
  order by value;



// ─────────────────────────────────────────────────────────────────────────
  //  TransactionTypes — no dependency
  // ─────────────────────────────────────────────────────────────────────────
  entity TransactionTypes as select distinct
    TransactionType as value,
    Description as text
  from bom.TransactionTypes
  order by value;
}
// service BOMService {
// @readonly
//     @Capabilities.SortRestrictions.Sortable: true
//     entity BOMHierarchy as projection on bom.BOMHierarchyNode;


//     // Value Help Entities
//     entity PlanningVersions as projection on bom.PlanningVersions;
//     entity Years            as projection on bom.Years;
//     entity Periods          as projection on bom.Periods;
//     entity OrgUnits         as projection on bom.OrgUnits;
//     entity ProductUnits     as projection on bom.ProductUnits;
//     entity TransactionTypes     as projection on bom.TransactionTypes;
// }