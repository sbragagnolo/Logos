"
I test the LogosResource model from the outside: the default empty state, the flat setters including the source FileReference and the name-based printing.
"
Class {
	#name : 'LogosResourceTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-Model',
	#package : 'Logos-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
LogosResourceTest >> testDefaults [

	| resource |
	resource := LogosResource new.
	self
		assert: resource name equals: '';
		assert: resource quote equals: '';
		assert: resource notes equals: '';
		assert: resource sourceReference isNil
]

{ #category : 'tests' }
LogosResourceTest >> testPrintStringShowsName [

	self assert: (LogosResource new name: 'Crónica de Cangzhou') printString equals: 'Crónica de Cangzhou'
]

{ #category : 'tests' }
LogosResourceTest >> testSetters [

	| resource |
	resource := LogosResource new name: 'Crónica de Cangzhou'.
	resource
		quote: 'La lanza divina fue temida en toda China';
		notes: 'Ficha de la biografía de Li Shuwen';
		sourceReference: 'source.md' asFileReference.
	self
		assert: resource name equals: 'Crónica de Cangzhou';
		assert: resource quote equals: 'La lanza divina fue temida en toda China';
		assert: resource notes equals: 'Ficha de la biografía de Li Shuwen';
		assert: resource sourceReference basename equals: 'source.md'
]
