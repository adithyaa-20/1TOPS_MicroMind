class c_326_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_326_5;
    c_326_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xz00zzx0x11z1z1010xzz0z10z101xxzzxxzzxzxxzzxxxzxzxxzxxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
