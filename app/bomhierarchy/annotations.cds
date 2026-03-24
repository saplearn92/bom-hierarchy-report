
using BOMHierarchyService as service from '../../srv/service';

// ─────────────────────────────────────────────────────────────────────────────
//  SELECTION PRESENTATION VARIANT
//  Controls initial display — filter bar expanded, table hidden until GO
// ─────────────────────────────────────────────────────────────────────────────

annotate BOMHierarchyService.BOMHierarchy {
  NodeId @Sisn.hierarchy.node.for;
  HierarchyLevel @Sisn.hierarchy.level.for;
  ParentNodeId @Sisn.hierarchy.parent.node.for;
  DrilldownState @Sisn.hierarchy.drill.state.for;
}

annotate service.BOMHierarchy with @(
  Capabilities.SearchRestrictions : { Searchable : false },
  UI.SelectionPresentationVariant #Default: {
    Text               : 'Default',
    SelectionVariant   : {
      Text            : 'Default Selection',
      SelectOptions   : []
    },
    PresentationVariant: {
      Text           : 'Default Presentation',
      SortOrder      : [
        {
          Property   : HierarchyLevel,
          Descending : false
        }
      ],
      Visualizations : ['@UI.LineItem']
    }
  },

// ─────────────────────────────────────────────────────────────────────────────
//  FILTER BAR — Mandatory Selection Fields
// ─────────────────────────────────────────────────────────────────────────────
  UI.SelectionFields: [
    PlanningVersion,
    Year,
    Period,
    OrganizationUnit,
    ProductUnit,
    ValuationType,
    TransactionType,
    LotSize
  ],

// ─────────────────────────────────────────────────────────────────────────────
//  TABLE COLUMNS
// ─────────────────────────────────────────────────────────────────────────────
  UI.LineItem: [
    {
      $Type : 'UI.DataField',
      Value : BOMText,
      Label : 'BOM Text',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : NodeId,
      Label : 'Node Id',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : PlanningVersion,
      Label : 'Planning Version',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : Year,
      Label : 'Year',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : Period,
      Label : 'Period',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : OrganizationUnit,
      Label : 'Org. Unit',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : OrganizationUnitDesc,
      Label : 'Org. Unit Desc.',
      ![@UI.Importance]: #Medium
    },
    {
      $Type : 'UI.DataField',
      Value : ProductUnit,
      Label : 'Product Unit',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : ProductUnitDesc,
      Label : 'Product Unit Desc.',
      ![@UI.Importance]: #Medium
    },
    {
      $Type : 'UI.DataField',
      Value : ValuationType,
      Label : 'Valuation Type',
      ![@UI.Importance]: #Medium
    },
    {
      $Type : 'UI.DataField',
      Value : TransactionType,
      Label : 'Transaction Type',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : NodeText,
      Label : 'Node Text',
      ![@UI.Importance]: #Medium
    },
    {
      $Type : 'UI.DataField',
      Value : ValuationClass,
      Label : 'Valuation Class',
      ![@UI.Importance]: #Low
    },
    {
      $Type : 'UI.DataField',
      Value : MaterialType,
      Label : 'Material Type',
      ![@UI.Importance]: #Low
    },
    {
      $Type : 'UI.DataField',
      Value : Quantity,
      Label : 'Quantity',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : LotSize,
      Label : 'Lot Size',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : GVC_RawMaterialVar,
      Label : 'GVC.Raw Material Var',
      ![@UI.Importance]: #Low
    },
    {
      $Type : 'UI.DataField',
      Value : GVC_OverheadVar,
      Label : 'GVC.Overhead Var',
      ![@UI.Importance]: #Low
    },
    {
      $Type : 'UI.DataField',
      Value : G_ConsolidatedCosts,
      Label : 'G.Consolidated Costs',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : TotalGroupRevenues,
      Label : 'Total Group Revenues',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : GroupUPI,
      Label : 'Group UPI',
      ![@UI.Importance]: #High
    },
    {
      $Type : 'UI.DataField',
      Value : L_TotalCosts,
      Label : 'L.Total Costs',
      ![@UI.Importance]: #Medium
    },
    {
      $Type : 'UI.DataField',
      Value : TotalLocalRevenues,
      Label : 'Total Local Revenues',
      ![@UI.Importance]: #Medium
    },
    {
      $Type : 'UI.DataField',
      Value : LocalUPI,
      Label : 'Local UPI',
      ![@UI.Importance]: #Medium
    }
  ],

  UI.HeaderInfo: {
    TypeName       : 'BOM Node',
    TypeNamePlural : 'BOM Hierarchy',
    Title          : { Value: BOMText },
    Description    : { Value: NodeText }
  },

  UI.Facets: [
    {
      $Type  : 'UI.ReferenceFacet',
      Target : '@UI.FieldGroup#General',
      Label  : 'General'
    },
    {
      $Type  : 'UI.ReferenceFacet',
      Target : '@UI.FieldGroup#OrgProduct',
      Label  : 'Organization and Product'
    },
    {
      $Type  : 'UI.ReferenceFacet',
      Target : '@UI.FieldGroup#GVCCosts',
      Label  : 'GVC Cost Details'
    }
  ],

  UI.FieldGroup #General: {
    Label: 'General Information',
    Data: [
      { $Type: 'UI.DataField', Value: NodeId,          Label: 'Node Id' },
      { $Type: 'UI.DataField', Value: PlanningVersion, Label: 'Planning Version' },
      { $Type: 'UI.DataField', Value: Year,            Label: 'Year' },
      { $Type: 'UI.DataField', Value: Period,          Label: 'Period' },
      { $Type: 'UI.DataField', Value: DrilldownState,  Label: 'State' },
      { $Type: 'UI.DataField', Value: HierarchyLevel,  Label: 'Level' },
      { $Type: 'UI.DataField', Value: LotSize,         Label: 'Lot Size' }
    ]
  },

  UI.FieldGroup #OrgProduct: {
    Label: 'Organization and Product',
    Data: [
      { $Type: 'UI.DataField', Value: OrganizationUnit,     Label: 'Org. Unit' },
      { $Type: 'UI.DataField', Value: OrganizationUnitDesc, Label: 'Org. Unit Desc.' },
      { $Type: 'UI.DataField', Value: ProductUnit,          Label: 'Product Unit' },
      { $Type: 'UI.DataField', Value: ProductUnitDesc,      Label: 'Product Unit Desc.' },
      { $Type: 'UI.DataField', Value: ValuationType,        Label: 'Valuation Type' },
      { $Type: 'UI.DataField', Value: TransactionType,      Label: 'Transaction Type' },
      { $Type: 'UI.DataField', Value: MaterialType,         Label: 'Material Type' },
      { $Type: 'UI.DataField', Value: Quantity,             Label: 'Quantity' },
      { $Type: 'UI.DataField', Value: QuantityUnit,         Label: 'Unit' },
      { $Type: 'UI.DataField', Value: IsLeaf,               Label: 'Is Leaf' }
    ]
  },

  UI.FieldGroup #GVCCosts: {
    Label: 'GVC Cost Details',
    Data: [
      { $Type: 'UI.DataField', Value: GVC_RawMaterialVar,   Label: 'Raw Material Var' },
      { $Type: 'UI.DataField', Value: GVC_FreightCustom,    Label: 'Freight/Custom' },
      { $Type: 'UI.DataField', Value: GVC_ExternalActivity, Label: 'External Activity' },
      { $Type: 'UI.DataField', Value: GVC_OverheadVar,      Label: 'Overhead Var' },
      { $Type: 'UI.DataField', Value: GFC_OverheadFix,      Label: 'Overhead Fix' },
      { $Type: 'UI.DataField', Value: GVC_MiscCosts,        Label: 'Misc Costs' },
      { $Type: 'UI.DataField', Value: G_ConsolidatedCosts,  Label: 'Consolidated Costs' },
      { $Type: 'UI.DataField', Value: TotalGroupRevenues,   Label: 'Total Group Revenues' },
      { $Type: 'UI.DataField', Value: GroupUPI,             Label: 'Group UPI' },
      { $Type: 'UI.DataField', Value: L_TotalCosts,         Label: 'Local Total Costs' },
      { $Type: 'UI.DataField', Value: TotalLocalRevenues,   Label: 'Total Local Revenues' },
      { $Type: 'UI.DataField', Value: LocalUPI,             Label: 'Local UPI' }
    ]
  },

Aggregation.RecursiveHierarchy #BOMHierarchy: {
    NodeProperty                 : NodeId,
    ParentNavigationProperty     : parent,
    
}

);

// ─────────────────────────────────────────────────────────────────────────────
//  FIELD-LEVEL ANNOTATIONS — Value Helps + Cascade + Mandatory
// ─────────────────────────────────────────────────────────────────────────────
annotate service.BOMHierarchy with {

  PlanningVersion @(
    Common.Label                   : 'Planning Version',
    Common.FieldControl            : #Mandatory,
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      CollectionPath: 'PlanningVersions',
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : PlanningVersion,
          ValueListProperty : 'value'
        }
      ]
    }
  );

  Year @(
    Common.Label: 'Year',
    Common.ValueList: {
      CollectionPath : 'Years',
      SearchSupported: false,
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : Year,
          ValueListProperty : 'value'
        },
        {
          $Type             : 'Common.ValueListParameterIn',
          LocalDataProperty : PlanningVersion,
          ValueListProperty : 'PlanningVersion'
        }
      ]
    }
  );

  Period @(
    Common.Label: 'Period',
    Common.ValueList: {
      CollectionPath : 'Periods',
      SearchSupported: false,
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : Period,
          ValueListProperty : 'value'
        },
        {
          $Type             : 'Common.ValueListParameterIn',
          LocalDataProperty : PlanningVersion,
          ValueListProperty : 'PlanningVersion'
        },
        {
          $Type             : 'Common.ValueListParameterIn',
          LocalDataProperty : Year,
          ValueListProperty : 'Year'
        }
      ]
    }
  );

  OrganizationUnit @(
    Common.Label        : 'Organization Unit',
    Common.FieldControl : #Mandatory,
    Common.ValueList: {
      CollectionPath : 'OrganizationUnits',
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : OrganizationUnit,
          ValueListProperty : 'value'
        },
        {
          $Type             : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty : 'text'
        }
      ]
    }
  );

  ProductUnit @(
    Common.Label: 'Product Unit',
    Common.ValueList: {
      CollectionPath : 'ProductUnits',
      SearchSupported: false,
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : ProductUnit,
          ValueListProperty : 'value'
        },
        {
          $Type             : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty : 'text'
        },
        {
          $Type             : 'Common.ValueListParameterIn',
          LocalDataProperty : OrganizationUnit,
          ValueListProperty : 'OrganizationUnit'
        }
      ]
    }
  );

  ValuationType @(
    Common.Label: 'Valuation Type',
    Common.ValueList: {
      CollectionPath : 'ValuationTypes',
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : ValuationType,
          ValueListProperty : 'value'
        }
      ]
    }
  );

  TransactionType @(
    Common.Label: 'Transaction Type',
    Common.ValueList: {
      CollectionPath : 'TransactionTypes',
      Parameters: [
        {
          $Type             : 'Common.ValueListParameterOut',
          LocalDataProperty : TransactionType,
          ValueListProperty : 'value'
        },
        {
          $Type             : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty : 'text'
        }
      ]
    }
  );

  LotSize @(
    Common.Label: 'Lot Size',
    UI.ExcludeFromNavigationContext: true
  );

  // ── Hidden technical columns
  IsLeaf         @UI.Hidden: true;
  DrilldownState @UI.Hidden: true;
  HierarchyLevel @UI.Hidden: true;
  ParentNodeId   @UI.Hidden: true;

  // ── Currency unit references
  GVC_RawMaterialVar   @Measures.ISOCurrency: Currency;
  GVC_FreightCustom    @Measures.ISOCurrency: Currency;
  GVC_ExternalActivity @Measures.ISOCurrency: Currency;
  GVC_ProdPersonnelVar @Measures.ISOCurrency: Currency;
  GFC_ProdPersonnelFix @Measures.ISOCurrency: Currency;
  GVC_MachineCostsVar  @Measures.ISOCurrency: Currency;
  GFC_MachineCostsFix  @Measures.ISOCurrency: Currency;
  GVC_OverheadVar      @Measures.ISOCurrency: Currency;
  GFC_OverheadFix      @Measures.ISOCurrency: Currency;
  GVC_MiscCosts        @Measures.ISOCurrency: Currency;
  G_ConsolidatedCosts  @Measures.ISOCurrency: Currency;
  TotalGroupRevenues   @Measures.ISOCurrency: Currency;
  GroupUPI             @Measures.ISOCurrency: Currency;
  L_TotalCosts         @Measures.ISOCurrency: Currency;
  TotalLocalRevenues   @Measures.ISOCurrency: Currency;
  LocalUPI             @Measures.ISOCurrency: Currency;
}
