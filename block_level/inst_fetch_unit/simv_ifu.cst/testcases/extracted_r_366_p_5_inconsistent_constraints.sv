class c_366_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_366_5;
    c_366_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx0xx11z00zxxx1z1z00zz01zz1z00zxxzxxxxzzxxxxxzxzzzzxxzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
