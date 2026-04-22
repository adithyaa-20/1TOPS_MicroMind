`ifndef UARTTXSEQUENCEPKG_INCLUDED_
`define UARTTXSEQUENCEPKG_INCLUDED_
package UartTxSequencePkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import UartGlobalPkg::*;
  import UartTxPkg::*;

`ifndef UARTTXBASESEQUENCE_INCLUDED_
`define UARTTXBASESEQUENCE_INCLUDED_

class UartTxBaseSequence extends uvm_sequence#(UartTxTransaction);
  `uvm_object_utils(UartTxBaseSequence)
  
  extern function new(string name = "UartTxBaseSequence");
  extern virtual task body();
  UartTxAgentConfig uartTxAgentConfig_;
endclass : UartTxBaseSequence

function  UartTxBaseSequence :: new(string name= "UartTxBaseSequence");
  super.new(name);
endfunction : new

task UartTxBaseSequence :: body();
 super.body();
endtask : body

 
`endif   

`ifndef UARTTXBASESEQUENCEWITHPATTERN_INCLUDED_
`define UARTTXBASESEQUENCEWITHPATTERN_INCLUDED_

class UartTxBaseSequenceWithPattern extends UartTxBaseSequence;
  `uvm_object_utils(UartTxBaseSequenceWithPattern)
  
  extern function new(string name = "UartTxBaseSequenceWithPattern");
  extern virtual task body();
  rand int packetsNeeded;
  rand logic[DATA_WIDTH-1:0]patternToTransmit;
endclass : UartTxBaseSequenceWithPattern

function  UartTxBaseSequenceWithPattern :: new(string name= "UartTxBaseSequenceWithPattern");
  super.new(name);
endfunction : new

task UartTxBaseSequenceWithPattern :: body();
  req = UartTxTransaction :: type_id :: create("req");
    start_item(req);
    if(!(req.randomize() with{transmissionData == patternToTransmit;}))
      `uvm_fatal("[tx sequence]","randomization failed")
    req.print();
    finish_item(req);
endtask : body
 
`endif   

`ifndef UARTTXTRANSMITTERSEQUENCE_INCLUDED_
`define UARTTXTRANSMITTERSEQUENCE_INCLUDED_

class UartTxTransmitterSequence extends UartTxBaseSequence;
  `uvm_object_utils(UartTxTransmitterSequence)
  
  extern function new(string name = "UartTxTransmitterSequence");
  extern virtual task body();
  extern task setConfig(UartTxAgentConfig uartTxAgentConfig);
endclass : UartTxTransmitterSequence

function  UartTxTransmitterSequence :: new(string name= "UartTxTransmitterSequence");
  super.new(name);
endfunction : new

task UartTxTransmitterSequence :: body();
  if (uartTxAgentConfig_ == null)
    `uvm_fatal("[TX SEQUENCE]", "uartTxAgentConfig_ is NULL in body")
 req = UartTxTransaction :: type_id :: create("req");
 start_item(req);
 if(!(req.randomize()))
   `uvm_fatal("[tx sequence]","randomization failed")
 
 req.print();
 finish_item(req);
endtask : body

task UartTxTransmitterSequence::setConfig(UartTxAgentConfig uartTxAgentConfig);
 this.uartTxAgentConfig_ = uartTxAgentConfig;
 
  if (this.uartTxAgentConfig_ == null)
    `uvm_fatal("[TX SEQUENCE]", "uartTxAgentConfig_ is NULL inside setConfig")
  else
    `uvm_info("[TX SEQUENCE]", "uartTxAgentConfig_ successfully set", UVM_MEDIUM)
endtask
 
`endif   


endpackage
`endif
