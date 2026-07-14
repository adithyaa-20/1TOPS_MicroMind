class c_287_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_287_5;
    c_287_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011zz010xxz00z0x1xz100z1x01x0z0xxxzxxxzzxxzzzzzxzzzxzzzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
