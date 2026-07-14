class c_219_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_219_5;
    c_219_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1110zzzzz10z010z01xzzz10xxzz0xzzzxxzzzxzzzxxzzzzzzzzzzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
