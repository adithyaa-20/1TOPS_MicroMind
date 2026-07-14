class c_224_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_224_5;
    c_224_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010010xx1x1x10zxxxx0zxxx1zzzzxzzxzxzzxxzxxxxzzxzzzxzzxzzxxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
