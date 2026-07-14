class c_331_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_331_5;
    c_331_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z101x0x00zxxx11111xz0x0xxz110xxzxxzxxxzzzxxxzxzxzzzzxxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
