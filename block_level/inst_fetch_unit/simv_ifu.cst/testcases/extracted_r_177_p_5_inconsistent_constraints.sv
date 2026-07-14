class c_177_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_177_5;
    c_177_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x001000z1z0zx1z1100010zz0xz0zzxxzzxzzzzzxxxzzzzxzxzzzzzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
