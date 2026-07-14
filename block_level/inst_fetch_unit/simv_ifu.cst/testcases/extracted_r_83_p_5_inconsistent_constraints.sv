class c_83_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_83_5;
    c_83_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx011xz11111xxx0x1zxx101x11x00x1zzzzxzxxxxzxzxzxxxzzxzzzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
