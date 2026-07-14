class c_101_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_101_5;
    c_101_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxx0xz0zz01z0zz10010x00x00z11xzzzxxxzxxxxzxxxzzzzxxxxzzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
