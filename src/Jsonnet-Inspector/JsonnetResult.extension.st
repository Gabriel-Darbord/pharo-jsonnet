Extension { #name : 'JsonnetResult' }

{ #category : '*Jsonnet-Inspector' }
JsonnetResult >> inspectionJSON: aBuilder [
	"Show the whole result. This evaluates every visible field."

	<inspectorPresentationOrder: 10 title: 'JSON'>
	^ aBuilder newText
		  text: ([ self json ]
				   on: JsonnetError
				   do: [ :error | error report ]);
		  beNotEditable;
		  yourself
]

{ #category : '*Jsonnet-Inspector' }
JsonnetResult >> inspectionParts: aBuilder [
	"Show the outermost object or array. A double click evaluates one row, and nothing else."

	<inspectorPresentationOrder: 0 title: 'Fields'>
	| tree |
	tree := aBuilder newTreeTable.
	tree
		beResizable;
		addColumn: (SpStringTableColumn title: 'Name' evaluated: [ :each | each name ]);
		addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | each valueText ]);
		addColumn: (SpStringTableColumn title: 'Written as' evaluated: [ :each | each visibilityText ]);
		addColumn: (SpStringTableColumn title: 'Written at' evaluated: [ :each | each originText ]);
		addColumn: (SpStringTableColumn title: 'Overrides' evaluated: [ :each | each overriddenText ]);
		roots: (JsonnetInspectedPart partsOf: root in: self);
		children: [ :each | each parts ];
		whenActivatedDo: [ :selection |
				selection selectedItem evaluate.
				tree refresh ].
	^ tree
]
