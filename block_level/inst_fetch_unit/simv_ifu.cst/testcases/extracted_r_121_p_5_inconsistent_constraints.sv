class c_121_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_121_5;
    c_121_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z0xzz1x0xx110x101z011zz01zz1zzzxxxxzzzzxzxzzzxxxzzxxzxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
