class c_345_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_345_5;
    c_345_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx1zzz111z0111z0z1z0001xxx001xxzxzxxzzxxxzzzzxzzzxxzzzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
