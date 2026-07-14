class c_77_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_77_5;
    c_77_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x0x1zz0x0zx00zzx1zxx0101x01x11xzxzzzxzxxzzxzxxzzzxzzzzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
