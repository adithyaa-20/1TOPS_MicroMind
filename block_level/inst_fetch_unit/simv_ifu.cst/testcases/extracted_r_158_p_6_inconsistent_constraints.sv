class c_158_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_158_6;
    c_158_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1100z11111xz1xzxxx11xxxzzzxxxzxxzxzxxzzzzxxzzzxzxxzzzzxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
