class c_204_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_204_6;
    c_204_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x10zx0z010zxz01zz1x1x1xzz0111zxzzzzzzxzxxxxxzxxxzzxxxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
