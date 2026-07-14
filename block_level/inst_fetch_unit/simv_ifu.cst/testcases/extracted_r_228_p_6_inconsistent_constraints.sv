class c_228_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_228_6;
    c_228_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000111zz0000x1zz11x0xz000111x1x0xzzzxzxzzxzxxxzxxxzxzzzxzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
