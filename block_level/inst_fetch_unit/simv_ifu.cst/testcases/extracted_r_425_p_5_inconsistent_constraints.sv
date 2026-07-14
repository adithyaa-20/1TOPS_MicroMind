class c_425_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_425_5;
    c_425_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz000xxx0zz0x1010x1xx1x0x1z1xz1xxzxxxxzzxzzzzxzxzxxxzxzzxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
