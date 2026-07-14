class c_305_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_305_5;
    c_305_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z1xz00x11x010zz1xzxx1xz1z1z1xxxxxzxxzxxzxxxzzzzxzxzxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
