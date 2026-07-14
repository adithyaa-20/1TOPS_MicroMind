class c_116_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_116_6;
    c_116_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z11000011zzxzx1z01000z1x0x1x100xzxzzxzzzxzzzxxzxzzzxzxxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
