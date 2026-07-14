class c_5_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_5_5;
    c_5_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z01zzzxz01zxzz1z1x1z1xz111x1xxxxxxzzxzxzxxxzzzzxzxzzzzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
