class c_435_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_435_5;
    c_435_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011xxz1zz01zzx01xx00x10z1xxxxzzzzzxxzxxxzzxzzxzxxzzzxzxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
