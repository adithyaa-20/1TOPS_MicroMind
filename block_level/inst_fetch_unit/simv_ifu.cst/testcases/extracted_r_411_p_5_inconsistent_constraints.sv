class c_411_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_411_5;
    c_411_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100xxxxzxzxxzz11100xx11x0110z1zxxxxzxxxzzxzxxzxxzxxxzxzxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
