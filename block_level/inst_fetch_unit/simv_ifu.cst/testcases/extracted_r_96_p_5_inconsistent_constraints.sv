class c_96_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_96_5;
    c_96_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz00xzz01xz000xx01001xx01zz1zzzxxxxzxxxxzxxxzzxzzzxxxzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
