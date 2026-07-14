class c_50_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_50_6;
    c_50_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11010xzx1x0011z010zz0zz0001xxzzzxxzzzzxxxxxzzxzzxzzxxxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
