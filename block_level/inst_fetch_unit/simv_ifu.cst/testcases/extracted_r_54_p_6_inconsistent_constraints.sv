class c_54_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_54_6;
    c_54_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11xx100xx1z01x1z000100xz1z0xxxxzxxzzxzzxxzzxzxxxzxxxxxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
