class c_267_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_267_5;
    c_267_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx010z000xz1010zzxx011101x0xz1zzzxzzxxzzxzxxxxzxzzzxzxzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
