class c_142_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_142_5;
    c_142_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxzx000xz11z0x1z0zxx01x00xzz01zzzzxzzxzzzxxzxzzzxxzzzxzzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
