class c_250_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_250_6;
    c_250_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz1z1xx1xzx110101x1xzz101xzzx0xxxxxxxxxxzzzzzzzzzzxzxxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
