class c_186_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_186_6;
    c_186_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111z110zzz0z00x1xzzxz00zzzxx1z0xxxxzxxzxxzxxzxxxxxxzzxzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
