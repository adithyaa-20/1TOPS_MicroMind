class c_45_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_45_5;
    c_45_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zxx11xz1x110xzz10z0zz1000xx0xzzxxxzxzxxzzzzxzzzxzzzxzxxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
