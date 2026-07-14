class c_201_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_201_5;
    c_201_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x111z0xxxz01zz1110x0zx0xxxx0zzxxzxxzxxzzzzzzzzzzzzzxxxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
