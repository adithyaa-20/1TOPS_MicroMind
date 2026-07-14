class c_109_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_109_5;
    c_109_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z11010xzzx00zxzz00xx0x11xxzzxzzxxxzzzxxxzxzxzzxzzzxxzzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
