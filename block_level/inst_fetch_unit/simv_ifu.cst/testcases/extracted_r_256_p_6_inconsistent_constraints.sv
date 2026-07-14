class c_256_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_256_6;
    c_256_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11101xzz1zzxxz1z01zxx1x110zz1xxxzzzxzzxxxzxxxxxxzxxxxzxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
