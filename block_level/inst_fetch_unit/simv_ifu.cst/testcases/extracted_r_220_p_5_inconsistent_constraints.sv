class c_220_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_220_5;
    c_220_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010zz00z0100xz0xx1z11x010z1zzzzzzzxxxxxxxxzzxxxxzxzzzzxxxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
