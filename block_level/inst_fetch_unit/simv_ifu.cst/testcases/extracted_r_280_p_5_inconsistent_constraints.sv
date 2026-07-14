class c_280_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_280_5;
    c_280_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzzxxx1110z00100z1z1z1xxxx10xx0zxzxzxxzxxzzzxxzxzzzzxxxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
