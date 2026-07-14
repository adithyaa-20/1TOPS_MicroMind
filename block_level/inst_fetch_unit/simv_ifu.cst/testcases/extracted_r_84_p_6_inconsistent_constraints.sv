class c_84_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_84_6;
    c_84_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzzxzzzxz101z100z100zzzx1111zxxxxzxxxxxxzxxxzxzxxxxxxxzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
