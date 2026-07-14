class c_53_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_53_5;
    c_53_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x01x11xx1xz000zzxxz1x000x1zxz0xzzzzzxxzxxzzzxxzzzxzzxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
