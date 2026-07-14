class c_110_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_110_6;
    c_110_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0x0x0z0zx1z0zz1xx111zxx1xxz111zxxzxxxxxzxxzxzzxxzzxzxxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
