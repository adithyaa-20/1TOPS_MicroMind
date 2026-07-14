class c_388_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_388_5;
    c_388_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x110xzzxxx11x0zzz00zzzz1xz011xxxzxxzxzxzxzzzzzzzxzxzxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
