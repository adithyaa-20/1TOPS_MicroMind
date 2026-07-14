class c_364_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_364_5;
    c_364_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111xz0x00zzx1101xx1zxz01zxz1z1z1zzzxxxzzxzxxzxxxxzzxxxxxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
