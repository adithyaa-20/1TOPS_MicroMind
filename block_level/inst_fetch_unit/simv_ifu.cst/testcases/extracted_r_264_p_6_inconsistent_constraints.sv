class c_264_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_264_6;
    c_264_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1z1xz1x0zzxx1xx01xz1xzx0110xzzzzxzzxxxxxxzxzzzxzzzzzzzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
