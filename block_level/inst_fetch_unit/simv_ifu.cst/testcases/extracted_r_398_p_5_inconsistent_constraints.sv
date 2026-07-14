class c_398_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_398_5;
    c_398_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz111x11zx1x0x10xx00xx011zxz11xxzzxxzxxxzxxzxxxzzxxzzzxzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
