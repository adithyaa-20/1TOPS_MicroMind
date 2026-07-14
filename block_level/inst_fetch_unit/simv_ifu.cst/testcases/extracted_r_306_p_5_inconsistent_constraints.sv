class c_306_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_306_5;
    c_306_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z00z01x0xzz1z1zzx0z11z0x0xx0xxxxzxxxzxzzzzzxzzxzzxxxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
