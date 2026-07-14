class c_30_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_30_5;
    c_30_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10z01100xxxz1x0xxz1z0z0xx000x0xxzzxzxzxxzzzxzxxzxzzxzzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
