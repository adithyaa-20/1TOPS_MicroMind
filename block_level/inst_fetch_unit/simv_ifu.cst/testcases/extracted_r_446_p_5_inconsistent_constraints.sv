class c_446_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_446_5;
    c_446_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx000xzxzxzx0z1z0x1x0110x01xz01zxxxxxxxzxzzxxzzxzxzzzzzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
