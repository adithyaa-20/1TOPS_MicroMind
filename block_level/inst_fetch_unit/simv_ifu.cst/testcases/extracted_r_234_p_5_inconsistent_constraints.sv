class c_234_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_234_5;
    c_234_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x1xz010x11000zxx1z00x10x1xz1zxxxzxzzzxxzzzxxxxxzxxzzzxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
