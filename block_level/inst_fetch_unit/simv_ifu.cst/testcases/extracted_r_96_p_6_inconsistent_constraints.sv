class c_96_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_96_6;
    c_96_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzz0zx110x10x1xz1101x0xxxz1xx1xzxxzzxzzxzxxzxxxzxzxzzxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
