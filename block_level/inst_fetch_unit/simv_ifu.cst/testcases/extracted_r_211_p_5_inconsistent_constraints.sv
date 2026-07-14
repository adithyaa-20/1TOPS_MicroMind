class c_211_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_211_5;
    c_211_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x101x10z10x1z0x1110xzz1x11110zzxxxxzzxzxzxxzxzxxxzxzzzzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
