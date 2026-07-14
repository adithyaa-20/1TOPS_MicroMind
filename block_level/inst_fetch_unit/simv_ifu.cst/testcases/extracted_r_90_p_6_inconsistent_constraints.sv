class c_90_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_90_6;
    c_90_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z111001x000xzz101011z001x0xzz0xzxzzxxxzxxxzzzxxxxzzxzxxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
