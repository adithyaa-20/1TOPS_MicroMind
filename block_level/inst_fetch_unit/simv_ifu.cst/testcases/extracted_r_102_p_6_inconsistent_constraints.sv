class c_102_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_102_6;
    c_102_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111111zx11z101z1x110z0zxz111000xxzzzxxzzxxxzxzzxzzxzxzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
