sap.ui.require(
    [
        'sap/fe/test/JourneyRunner',
        'exa/gvc/bomhierarchy/test/integration/FirstJourney',
		'exa/gvc/bomhierarchy/test/integration/pages/BOMHierarchyList',
		'exa/gvc/bomhierarchy/test/integration/pages/BOMHierarchyObjectPage'
    ],
    function(JourneyRunner, opaJourney, BOMHierarchyList, BOMHierarchyObjectPage) {
        'use strict';
        var JourneyRunner = new JourneyRunner({
            // start index.html in web folder
            launchUrl: sap.ui.require.toUrl('exa/gvc/bomhierarchy') + '/index.html'
        });

       
        JourneyRunner.run(
            {
                pages: { 
					onTheBOMHierarchyList: BOMHierarchyList,
					onTheBOMHierarchyObjectPage: BOMHierarchyObjectPage
                }
            },
            opaJourney.run
        );
    }
);