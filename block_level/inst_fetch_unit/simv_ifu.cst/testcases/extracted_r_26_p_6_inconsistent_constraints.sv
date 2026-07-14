class c_26_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_26_6;
    c_26_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0xz0zzx0z1zx1z0x1x0xxzz10xxz1zzxxxzzxxxzzzxzxxxzzzxxzzxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
