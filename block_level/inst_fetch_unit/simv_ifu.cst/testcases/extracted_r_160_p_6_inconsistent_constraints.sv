class c_160_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_160_6;
    c_160_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx00101z00zz01101110x000zz1x00xzzxxzzxxzxzzzzzxxzzxzxzzxxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
