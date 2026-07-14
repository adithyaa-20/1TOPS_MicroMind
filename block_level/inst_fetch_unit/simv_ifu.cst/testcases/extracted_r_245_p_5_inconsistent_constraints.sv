class c_245_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_245_5;
    c_245_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x0z0xxzzz00zzz0x1z1xxz10z1010zzzxzzzxzzxxxzzzxzzzzxxxzxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
