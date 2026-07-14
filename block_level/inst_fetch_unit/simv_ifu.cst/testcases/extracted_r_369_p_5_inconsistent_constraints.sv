class c_369_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_369_5;
    c_369_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zx0zzxxz1xxzz1zz1xx01xzx110z1zzzzzzxzxxxxzzzxxxxxzxzzzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
